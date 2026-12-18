// VisualSubSync_Baguette - voice prints for "Transcribe the audio" (GPL v2,
// like VSS). A 64-bit helper that VSS (32-bit) starts after CrispASR. Reads the 16 kHz
// mono s16le audio VSS already extracts, a list of phrases (first and last
// sample), runs a raw-sound voice-print model with ONNX Runtime on the GPU
// (CUDA or DirectML, if the onnxruntime.dll beside it has them) or the CPU
// (the default: as fast here, and no GPU files to ship), and writes one
// normalised print per phrase.
//   vss_voices <model.onnx> <audio.pcm> <phrases.txt> <prints.txt> [cpu|cuda|dml|auto]
// Environment: VSS_THREADS (CPU threads, 0 = ONNX Runtime's choice).
// phrases.txt: "<first sample> <end sample>" per line. prints.txt: a first
// line "device <name> dim <n>", then one line of numbers per phrase (zeros
// for a phrase too short to measure).
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <cstdio>
#include <cstdlib>
#include <cmath>
#include <string>
#include <vector>
#include <chrono>
#include "onnxruntime_c_api.h"

static const OrtApi* api;
static double now() { return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count(); }

static bool ok(OrtStatus* s, const char* what, bool fatal = true) {
    if (!s) return true;
    fprintf(stderr, "%s: %s\n", what, api->GetErrorMessage(s));
    api->ReleaseStatus(s);
    if (fatal) exit(2);
    return false;
}

static std::wstring exeDir() {
    wchar_t b[MAX_PATH]; GetModuleFileNameW(nullptr, b, MAX_PATH);
    std::wstring s(b); return s.substr(0, s.find_last_of(L"\\/") + 1);
}

static std::wstring widen(const char* s) {
    int n = MultiByteToWideChar(CP_UTF8, 0, s, -1, nullptr, 0);
    std::wstring w(n, 0); MultiByteToWideChar(CP_UTF8, 0, s, -1, &w[0], n); w.resize(n - 1); return w;
}

typedef OrtStatus*(ORT_API_CALL* DmlAppend)(OrtSessionOptions*, int);

// Tries one device; returns the session or nullptr.
static OrtSession* open(OrtEnv* env, const std::wstring& model, const std::string& dev, HMODULE ort) {
    OrtSessionOptions* so; ok(api->CreateSessionOptions(&so), "options");
    api->SetSessionGraphOptimizationLevel(so, ORT_ENABLE_ALL);
    bool good = true;
    if (dev == "cuda") {
        OrtCUDAProviderOptionsV2* co;
        good = ok(api->CreateCUDAProviderOptions(&co), "cuda options", false);
        if (good) {
            // every phrase has its own length: no cuDNN search per new length
            const char* algo = getenv("VSS_CUDNN_ALGO") ? getenv("VSS_CUDNN_ALGO") : "DEFAULT";
            const char* k[] = {"cudnn_conv_algo_search"}; const char* v[] = {algo};
            ok(api->UpdateCUDAProviderOptions(co, k, v, 1), "cuda algo", false);
            good = ok(api->SessionOptionsAppendExecutionProvider_CUDA_V2(so, co), "cuda", false);
            api->ReleaseCUDAProviderOptions(co);
        }
    } else if (dev == "dml") {
        DmlAppend f = (DmlAppend)GetProcAddress(ort, "OrtSessionOptionsAppendExecutionProvider_DML");
        if (!f) { fprintf(stderr, "dml: this onnxruntime.dll has no DirectML\n"); good = false; }
        else {
            api->DisableMemPattern(so);
            api->SetSessionExecutionMode(so, ORT_SEQUENTIAL);
            good = ok(f(so, 0), "dml", false);
        }
    } else {
        api->SetIntraOpNumThreads(so, getenv("VSS_THREADS") ? atoi(getenv("VSS_THREADS")) : 0);
    }
    OrtSession* s = nullptr;
    if (good && !ok(api->CreateSession(env, model.c_str(), so, &s), ("session " + dev).c_str(), false)) s = nullptr;
    api->ReleaseSessionOptions(so);
    return s;
}

int main(int argc, char** argv) {
    if (argc < 5) { fprintf(stderr, "vss_voices 1 - <model.onnx> <audio.pcm> <phrases.txt> <prints.txt> [cpu|cuda|dml|auto]\n"); return 1; }
    std::string want = argc > 5 ? argv[5] : "cpu";
    double t0 = now();

    // ONNX Runtime from this program's folder (DirectML.dll / CUDA dlls beside it)
    std::wstring dll = exeDir() + L"onnxruntime.dll";
    HMODULE ort = LoadLibraryExW(dll.c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
    if (!ort) { fprintf(stderr, "cannot load onnxruntime.dll (%lu)\n", GetLastError()); return 2; }
    typedef const OrtApiBase*(ORT_API_CALL* GetBase)(void);
    GetBase gb = (GetBase)GetProcAddress(ort, "OrtGetApiBase");
    api = gb ? gb()->GetApi(20) : nullptr;   // version 20: what every function here needs
    if (!api) { fprintf(stderr, "onnxruntime.dll too old\n"); return 2; }

    // audio
    FILE* fa = _wfopen(widen(argv[2]).c_str(), L"rb");
    if (!fa) { fprintf(stderr, "cannot read the audio\n"); return 2; }
    _fseeki64(fa, 0, SEEK_END); long long bytes = _ftelli64(fa); _fseeki64(fa, 0, SEEK_SET);
    std::vector<int16_t> pcm((size_t)(bytes / 2));
    fread(pcm.data(), 2, pcm.size(), fa); fclose(fa);

    // phrases
    std::vector<std::pair<long long, long long>> ph;
    FILE* fp = _wfopen(widen(argv[3]).c_str(), L"r");
    if (!fp) { fprintf(stderr, "cannot read the phrases\n"); return 2; }
    long long a, z;
    while (fscanf(fp, "%lld %lld", &a, &z) == 2) ph.push_back({a, z});
    fclose(fp);
    double tRead = now();

    OrtEnv* env; ok(api->CreateEnv(ORT_LOGGING_LEVEL_ERROR, "vss_voices", &env), "env");
    std::wstring model = widen(argv[1]);
    std::vector<std::string> order = want == "auto" ? std::vector<std::string>{"cuda", "dml", "cpu"} : std::vector<std::string>{want};
    OrtSession* s = nullptr; std::string dev;
    for (auto& d : order) { s = open(env, model, d, ort); if (s) { dev = d; break; } }
    if (!s) { fprintf(stderr, "no device could run the model\n"); return 3; }
    double tOpen = now();

    OrtAllocator* al; ok(api->GetAllocatorWithDefaultOptions(&al), "allocator");
    char *inName, *outName;
    ok(api->SessionGetInputName(s, 0, al, &inName), "input");
    ok(api->SessionGetOutputName(s, 0, al, &outName), "output");
    OrtMemoryInfo* mi; ok(api->CreateCpuMemoryInfo(OrtArenaAllocator, OrtMemTypeDefault, &mi), "meminfo");

    std::vector<std::vector<float>> out(ph.size());
    size_t dim = 0, done = 0;
    bool bucket = !(getenv("VSS_NO_BUCKET") && *getenv("VSS_NO_BUCKET") == '1');
    std::vector<float> x;
    for (size_t i = 0; i < ph.size(); i++) {
        long long b = ph[i].first < 0 ? 0 : ph[i].first, e = ph[i].second > (long long)pcm.size() ? (long long)pcm.size() : ph[i].second;
        if (e - b < 800) continue;                 // under 50 ms: nothing to measure
        x.assign(pcm.begin() + b, pcm.begin() + e);
        // A new input length costs the GPU ~45 ms of set-up (once per length):
        // lengths are rounded up to a few steps, the phrase repeated to fill
        // (same voice, so the print hardly moves).
        if (bucket) {
            size_t n = x.size(), st = n < 64000 ? 4000 : n < 160000 ? 8000 : n < 480000 ? 16000 : 32000;
            size_t m = (n + st - 1) / st * st;
            for (size_t k = n; k < m; k++) x.push_back(x[k - n]);
        }
        int64_t shape[2] = {1, (int64_t)x.size()};
        OrtValue* in = nullptr; OrtValue* o = nullptr;
        ok(api->CreateTensorWithDataAsOrtValue(mi, x.data(), x.size() * sizeof(float), shape, 2, ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT, &in), "tensor");
        ok(api->Run(s, nullptr, &inName, &in, 1, &outName, 1, &o), "run");
        float* p; ok(api->GetTensorMutableData(o, (void**)&p), "data");
        OrtTensorTypeAndShapeInfo* ti; ok(api->GetTensorTypeAndShape(o, &ti), "shape");
        size_t n; api->GetTensorShapeElementCount(ti, &n); api->ReleaseTensorTypeAndShapeInfo(ti);
        double norm = 0; for (size_t k = 0; k < n; k++) norm += (double)p[k] * p[k];
        norm = std::sqrt(norm); if (norm == 0) norm = 1;
        out[i].resize(n); for (size_t k = 0; k < n; k++) out[i][k] = (float)(p[k] / norm);
        dim = n; done++;
        api->ReleaseValue(o); api->ReleaseValue(in);
    }
    double tRun = now();

    FILE* fo = _wfopen(widen(argv[4]).c_str(), L"w");
    if (!fo) { fprintf(stderr, "cannot write the prints\n"); return 2; }
    fprintf(fo, "device %s dim %zu\n", dev.c_str(), dim);
    for (auto& v : out) {
        if (v.empty()) { for (size_t k = 0; k < dim; k++) fputs(k ? " 0" : "0", fo); }
        else for (size_t k = 0; k < dim; k++) fprintf(fo, k ? " %.7g" : "%.7g", v[k]);
        fputc('\n', fo);
    }
    fclose(fo);
    fprintf(stderr, "device %s: %zu prints of %zu phrases | read %.2f s, start model %.2f s, prints %.2f s, total %.2f s\n",
            dev.c_str(), done, ph.size(), tRead - t0, tOpen - tRead, tRun - tOpen, now() - t0);
    return 0;
}
