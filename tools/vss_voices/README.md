# vss_voices

The voice pack of "Transcribe the audio > Find who speaks" (since 1.0.0): one voice print per phrase, for `TrFindWhoSpeaks` in `TranscribeUnit.pas`.

- `vss_voices.cpp`: the program (64-bit, ONNX Runtime loaded from its own folder). Usage: `vss_voices.exe <model.onnx> <audio.pcm> <phrases.txt> <prints.txt> [cpu]`, with the audio in 16 kHz mono s16le, one phrase per line (`<first sample> <end sample>`, `0 0` for none), and the prints written as `device cpu dim 256` then one line of numbers per phrase (zeros: no print).
- `build.bat`: builds it with Visual Studio 2022 (`cl /O2 /EHsc /MT`). `inc\`: the headers of ONNX Runtime 1.32.0 (MIT).
- `make_model.py`: makes `voices_resnet34.onnx` from WeSpeaker's `voxceleb_resnet34_LM.onnx` (CC BY 4.0): the Kaldi filterbank (80 bins, mean removed) is put in front of the network, so that the model takes the raw sound. `python make_model.py voxceleb_resnet34_LM.onnx voices_resnet34.onnx [--check file.wav]` (`--check` compares with the original model on 20 clips; cosine 1.000000).

The pack (`vss-voices-1.zip`, a release of the VisualSubSync_Baguette-files repository): `vss_voices.exe`, `onnxruntime.dll` (ONNX Runtime 1.32.0, CPU, from the `onnxruntime` wheel), `voices_resnet34.onnx`, `README.txt` (the credits), `LICENSE_onnxruntime.txt` and `ThirdPartyNotices_onnxruntime.txt`. Its size and SHA-256 are in `TR_VOICES_*` of `TranscribeUnit.pas`: a new pack needs a new name (`vss-voices-2.zip`) and new constants.
