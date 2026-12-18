# VisualSubSync_Baguette - makes voices_resnet34.onnx, the model of
# vss_voices.exe: WeSpeaker's ResNet34-LM (CC BY 4.0, voxceleb_resnet34_LM.onnx
# from huggingface.co/Wespeaker/wespeaker-voxceleb-resnet34-LM) with its sound
# preparation put in front of it, in the same file: the input is the raw
# sound (16 kHz mono, int16-scale float samples, shape [1, N]), the output the
# 256-number voice print.
#
# The preparation is Kaldi's filterbank as WeSpeaker uses it (25 ms frames
# every 10 ms, DC offset removed, pre-emphasis 0.97, Hamming window, 512-point
# power spectrum, 80 mel bins from 20 Hz, log), then the mean over time
# removed. Written as matrix products so that it exports to ONNX; with
# --check it is compared with kaldi-native-fbank + the original model on
# random clips of a WAV file (cosine 1.000000 when it was made).
#
#   pip install torch onnx onnxruntime numpy [kaldi-native-fbank]
#   python make_model.py voxceleb_resnet34_LM.onnx voices_resnet34.onnx [--check file.wav]
import sys
import numpy as np
import torch, torch.nn as nn
import onnx, onnx.compose

class KaldiFbank(nn.Module):
    def __init__(self):
        super().__init__()
        L, S, NF, NB = 400, 160, 512, 80
        self.S = S
        self.register_buffer('frame', torch.eye(L)[:, None, :])
        D = np.eye(L) - 1.0 / L
        P = np.eye(L); P[np.arange(1, L), np.arange(0, L - 1)] = -0.97; P[0, 0] = 1 - 0.97
        n = np.arange(L); w = 0.54 - 0.46 * np.cos(2 * np.pi * n / (L - 1))
        M = D.T @ P.T @ np.diag(w)
        k = np.arange(NF // 2 + 1)
        C = np.cos(2 * np.pi * np.outer(n, k) / NF); Sn = -np.sin(2 * np.pi * np.outer(n, k) / NF)
        self.register_buffer('Mr', torch.tensor(M @ C, dtype=torch.float32))
        self.register_buffer('Mi', torch.tensor(M @ Sn, dtype=torch.float32))
        mel = lambda f: 1127.0 * np.log(1.0 + f / 700.0)
        lo, hi = mel(20.0), mel(8000.0); d = (hi - lo) / (NB + 1)
        fm = mel(np.arange(NF // 2) * 16000.0 / NF)
        W = np.zeros((NF // 2 + 1, NB))
        for b in range(NB):
            l, c, r = lo + b * d, lo + (b + 1) * d, lo + (b + 2) * d
            up = (fm > l) & (fm <= c); dn = (fm > c) & (fm < r)
            W[:NF // 2][up, b] = (fm[up] - l) / (c - l)
            W[:NF // 2][dn, b] = (r - fm[dn]) / (r - c)
        self.register_buffer('W', torch.tensor(W, dtype=torch.float32))

    def forward(self, x):                                   # [1, N]
        f = torch.nn.functional.conv1d(x[:, None, :], self.frame, stride=self.S)[0].T  # [T, 400]
        p = (f @ self.Mr) ** 2 + (f @ self.Mi) ** 2
        e = torch.log(torch.clamp(p @ self.W, min=1.1920929e-07))
        return (e - e.mean(dim=0, keepdim=True))[None]          # [1, T, 80]

def main(src, dst, wav=None):
    fe = dst + '.fbank.onnx'
    torch.onnx.export(KaldiFbank().eval(), torch.zeros(1, 32000), fe, opset_version=17,
                      do_constant_folding=True, input_names=['wave'], output_names=['feats_or_embs'],
                      dynamic_axes={'wave': {1: 'N'}}, dynamo=False)
    a = onnx.load(fe); b = onnx.load(src)
    a.ir_version = b.ir_version = min(a.ir_version, b.ir_version)
    b = onnx.version_converter.convert_version(b, 17)   # the original is opset 14
    m = onnx.compose.merge_models(a, b, io_map=[('feats_or_embs', 'feats')], prefix1='fb_', prefix2='')
    for nd in m.graph.node:
        for i, nm in enumerate(nd.input):
            if nm == 'fb_wave': nd.input[i] = 'wave'
    m.graph.input[0].name = 'wave'
    onnx.checker.check_model(m)
    onnx.save(m, dst)
    import os; os.remove(fe)
    if wav:
        import wave, onnxruntime as ort, kaldi_native_fbank as knf
        with wave.open(wav, 'rb') as w:
            audio = np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(np.float32)
        s = ort.InferenceSession(dst, providers=['CPUExecutionProvider'])
        r = ort.InferenceSession(src, providers=['CPUExecutionProvider'])
        def ref(x):
            o = knf.FbankOptions(); o.frame_opts.dither = 0.0; o.frame_opts.window_type = 'hamming'
            o.mel_opts.num_bins = 80; o.energy_floor = 0.0
            f = knf.OnlineFbank(o); f.accept_waveform(16000, x.tolist()); f.input_finished()
            F = np.array([f.get_frame(i) for i in range(f.num_frames_ready)], dtype=np.float32)
            return r.run(None, {'feats': (F - F.mean(axis=0))[None]})[0][0]
        rng = np.random.default_rng(1); worst = 1.0
        for _ in range(20):
            n = int(rng.integers(3200, 160000)); st = int(rng.integers(0, len(audio) - n))
            x = audio[st:st + n].copy()
            e = s.run(None, {'wave': x[None]})[0][0]; q = ref(x)
            worst = min(worst, float(e @ q / np.linalg.norm(e) / np.linalg.norm(q)))
        print('worst cosine against the original over 20 clips: %.6f' % worst)

if __name__ == '__main__':
    args = sys.argv[1:]
    wav = None
    if '--check' in args:
        k = args.index('--check'); wav = args[k + 1]; del args[k:k + 2]
    main(args[0], args[1], wav)
