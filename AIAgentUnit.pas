// -----------------------------------------------------------------------------
//  VisualSubSync
// -----------------------------------------------------------------------------
//  Copyright (C) 2003 Christophe Paris
// -----------------------------------------------------------------------------
//  This Program is free software; you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation; either version 2, or (at your option)
//  any later version.
//
//  This Program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with GNU Make; see the file COPYING.  If not, write to
//  the Free Software Foundation, 675 Mass Ave, Cambridge, MA 02139, USA.
//  http://www.gnu.org/copyleft/gpl.html
// -----------------------------------------------------------------------------
// Fork: AI without API keys (the user's own code agent) or with an
// OpenAI-compatible server (local or online).
//
// - Claude Code: the "claude" program installed on the PC is run with the
//   user's own sign-in (VSS never sees or stores an account), with NO tool
//   at all (--tools ""), no MCP server, no session saved, in an empty
//   folder: it can only read what VSS sends and answer with text. Nothing
//   it says is applied without the user's click.
// - OpenAI-compatible: POST <base URL>/chat/completions (Ollama, LM Studio,
//   OpenRouter, OpenAI...), the key is optional.
// -----------------------------------------------------------------------------

unit AIAgentUnit;

interface

uses Windows, SysUtils, Classes;

const
  // Fixed instructions, whatever the task.
  AI_SYSTEM_PROMPT =
    'You are a subtitling assistant inside the subtitle editor VisualSubSync. ' +
    'You only work on the subtitle of the open project that the message ' +
    'describes, with the context given there. You have no tools and no ' +
    'access to anything else: do not ask for files, do not browse. Follow ' +
    'the norms given in the message (characters per line, reading speed, ' +
    'language and typography). Answer only in the format the message asks ' +
    'for, with no introduction and no comment. The message may end with an ' +
    'instruction of the subtitler about this subtitle: follow it when it is ' +
    'about this subtitle, its translation or the work being subtitled. If it ' +
    'is about anything else, answer only: OFF-TOPIC';

  // "Get context": the only request allowed to search the web, and only
  // about the work being subtitled.
  AI_CONTEXT_SYSTEM_PROMPT =
    'You are a research assistant inside the subtitle editor VisualSubSync. ' +
    'You prepare the translation of the subtitles of one work (a series ' +
    'episode or a film): the message gives its file names and its dialogue. ' +
    'You may search the web, only about this work. Do not open, run or ' +
    'change anything on this computer. Answer only with what the message ' +
    'asks for, with no introduction and no comment.';

  // FEATURE: "AI checks" (AIChecksUnit.pas): a batch of subtitles checked for
  // what a rule cannot see (meaning, grammar, names, form of address...).
  AI_CHECKS_SYSTEM_PROMPT =
    'You are a subtitle proofreader inside the subtitle editor VisualSubSync. ' +
    'You check the subtitles of the open project that the message gives, with ' +
    'the context given there, only for the checks the message asks. You have ' +
    'no tools and no access to anything else: do not ask for files, do not ' +
    'browse. Report only real errors, not matters of taste: a subtitle is ' +
    'shorter and freer than the VO on purpose. Answer only with the JSON the ' +
    'message asks for, with no introduction and no comment.';

// The "claude" program: Configured when it exists, else the usual places
// (%USERPROFILE%\.local\bin, npm, PATH). '' when not found.
function FindClaudeCode(const Configured : string) : string;

// Runs Claude Code (claude -p) on Prompt, sent on its standard input.
// Model / Effort: '' = Claude Code's own default.
function RunClaudeCode(const Exe, Model, Effort, SystemPrompt, Prompt : string;
  AllowWeb : Boolean; TimeoutMs : Cardinal; out Answer, ErrorText : string) : Boolean;

// Is the program signed in? Asks "claude auth status" / "codex login
// status". Returns a line for the user ("Signed in: ...", "Not signed in",
// or why it could not be asked).
function AIAccountStatus(const Exe : string; IsCodex : Boolean; out SignedIn : Boolean) : string;

// The command line that signs in (to run in a console window: it opens the
// browser and waits for the sign-in).
function AISignInCommand(const Exe : string; IsCodex : Boolean) : string;

// The models Codex offers to this account (its own list, kept by Codex in
// %CODEX_HOME% or %USERPROFILE%\.codex\models_cache.json). Empty if none.
function CodexModels : TArray<string>;

// The "codex" program (OpenAI's Codex, signed in with a ChatGPT account):
// Configured when it exists, else the Codex app's own copy
// (%LOCALAPPDATA%\OpenAI\Codex\bin\...), npm, PATH. '' when not found.
function FindCodex(const Configured : string) : string;

// Runs Codex (codex exec) on Prompt, sent on its standard input.
// Model / Effort: '' = Codex's own default.
function RunCodex(const Exe, Model, Effort, SystemPrompt, Prompt : string;
  AllowWeb : Boolean; TimeoutMs : Cardinal; out Answer, ErrorText : string) : Boolean;

// POST BaseURL + '/chat/completions'.
function RunOpenAICompatible(const BaseURL, APIKey, Model, SystemPrompt,
  Prompt : string; TimeoutMs : Integer; out Answer, ErrorText : string;
  SendTemperature : Boolean = True; MaxTokens : Integer = 0) : Boolean;

// The API keys (AI list 0 Claude, 1 ChatGPT, 2 Gemini): the three accept the
// OpenAI request format at these addresses, so they go through
// RunOpenAICompatible with the same prompts as everything else.
const
  AI_API_URL : array[0..2] of string = (
    'https://api.anthropic.com/v1',
    'https://api.openai.com/v1',
    'https://generativelanguage.googleapis.com/v1beta/openai');
  AI_API_DEFAULT_MODEL : array[0..2] of string = (
    'claude-sonnet-5-5', 'gpt-6.2-sol', 'gemini-4-hydrogen');

// FEATURE: the exact model that gave the last answer in this thread (read
// from Claude Code's JSON output, from the header of codex exec, or from the
// "model" of the server's reply), then forgotten. '' when not known.
function TakeLastAIModel : string;

// FEATURE (0.9.2): the tokens of the last answer in this thread, as the AI
// counts them, then forgotten (Known = False when the AI did not say).
// Input: read for the first time; CacheWrite: kept by the AI to be read
// again; CacheRead: read again from that cache (cheaper); Output: written
// by the AI, its thinking included.
type
  TAIUsage = record
    Known : Boolean;
    Input, CacheWrite, CacheRead, Output : Int64;
    HasCost : Boolean;   // CostUSD is an estimate (API key, model in AI_PRICES)
    CostUSD : Double;
  end;

function TakeLastAIUsage : TAIUsage;
procedure AddAIUsage(var Total : TAIUsage; const U : TAIUsage);
// "12 345 tokens" (Long: with the four kinds and the estimate of the price)
function AIUsageText(const U : TAIUsage; Long : Boolean) : string;
// FEATURE (0.9.2): an estimate of the price of U with an API key, from the
// public prices of the model (per million tokens, AI_PRICES_DATE). False
// when the model is not in the list: no price is made up.
function AIEstimateCostUSD(const Model : string; var U : TAIUsage) : Boolean;
const
  AI_PRICES_DATE = '03/11/2026';

// Runs CmdLine in WorkDir, StdinText (UTF-8) on its input, collects its
// output and its errors (UTF-8). False on start failure or timeout.
function RunWithInput(const CmdLine, WorkDir, StdinText : string;
  TimeoutMs : Cardinal; out ExitCode : Integer; out Output, ErrorText : string) : Boolean;
function QuoteArg(const S : string) : string;

// FEATURE: the quota of the account as the last answer in this thread left
// it ("5 h: 12 %, week: 33 %"; Claude Code: from its own output), then
// forgotten. '' when not known.
function TakeLastAIQuota : string;

// FEATURE: the quota of the ChatGPT account used by Codex ("5 h: 0 %, week:
// 2 %"), asked to "codex app-server" (account/rateLimits/read: it reads the
// state, it uses nothing). '' when it could not be read.
function CodexQuota(const Exe : string) : string;

// One proposal per non-empty line of the answer, numbering ("1.", "2)",
// "-", "*") and surrounding quotes removed. "OK" alone gives no proposal.
// " | " stays as is (the caller turns it into a line break).
function ParseAIProposals(const Answer : string) : TArray<string>;

// FEATURE (0.9.2): what the user allowed in Preferences > AI. While one is
// False, VSS never starts that program (not even to ask whether the account
// is signed in), never reads its files, and sends nothing to that AI. All
// False until the settings are read: AI is off by default.
var
  AIAllowClaudeCode : Boolean = False;  // Claude, with the subscription (claude.exe)
  AIAllowCodex : Boolean = False;       // ChatGPT, with the subscription (codex.exe)
  AIAllowAPIKeys : Boolean = False;     // Claude, ChatGPT, Gemini with an API key
  AIAllowServer : Boolean = False;      // a server compatible with OpenAI

const
  AI_OFF_TEXT = 'This AI is not enabled. AI menu > AI settings: tick "Enable AI" and this AI.';

// True when BaseURL is one of the API addresses (AI_API_URL).
function IsAIAPIURL(const BaseURL : string) : Boolean;

// FEATURE (0.9.4): stop the request in progress. Each request runs in its own
// thread, with a number given by AISetRequestId in that thread.
// AICancelRequest(n) stops at once the program run for request n and the
// ones before it (Claude Code, Codex, and all they started). An HTTP request
// (API key, server) cannot be cut: the caller no longer waits for it.
procedure AISetRequestId(Id : Integer);
procedure AICancelRequest(Id : Integer);
function AIRequestCancelled : Boolean;

const
  AI_STOPPED_TEXT = 'Stopped by you: the request in progress was cancelled.';

implementation

uses StrUtils, IOUtils, System.Net.HttpClient, System.Net.URLClient,
  System.JSON;

var
  GAICancelledId : Integer = 0;

threadvar
  GAIRequestId : Integer;
  GLastAIModel : string;
  GLastAIQuota : string;
  GLastAIUsage : TAIUsage;

function TakeLastAIUsage : TAIUsage;
begin
  Result := GLastAIUsage;
  FillChar(GLastAIUsage, SizeOf(GLastAIUsage), 0);
end;

procedure AddAIUsage(var Total : TAIUsage; const U : TAIUsage);
begin
  if not U.Known then
    Exit;
  Total.Known := True;
  Inc(Total.Input, U.Input);
  Inc(Total.CacheWrite, U.CacheWrite);
  Inc(Total.CacheRead, U.CacheRead);
  Inc(Total.Output, U.Output);
  if U.HasCost then
  begin
    Total.HasCost := True;
    Total.CostUSD := Total.CostUSD + U.CostUSD;
  end;
end;

function TokenCount(N : Int64) : string;
var FS : TFormatSettings;
begin
  FS := TFormatSettings.Create;
  FS.ThousandSeparator := ' ';
  Result := FormatFloat('#,##0', N, FS);
end;

function AIUsageText(const U : TAIUsage; Long : Boolean) : string;
var FS : TFormatSettings;
begin
  if not U.Known then
    Exit('');
  FS := TFormatSettings.Invariant;
  Result := TokenCount(U.Input + U.CacheWrite + U.CacheRead + U.Output) + ' tokens';
  if Long then
  begin
    Result := Result + ' (read: ' + TokenCount(U.Input) + ', written to the cache: ' + TokenCount(U.CacheWrite) +
      ', read again from the cache: ' + TokenCount(U.CacheRead) + ', written by the AI: ' + TokenCount(U.Output) + ')';
    if U.HasCost then
      Result := Result + ', about $' + FormatFloat('0.000', U.CostUSD, FS) + ' with the API key (estimate, ' +
        'prices of ' + AI_PRICES_DATE + ')';
  end
  else if U.HasCost then
    Result := Result + ', ~$' + FormatFloat('0.00', U.CostUSD, FS);
end;

type
  TAIPrice = record
    Name : string;         // the start of the model's name
    InUSD, OutUSD, CacheReadUSD : Double;  // per million tokens
  end;

const
  // The public prices of the Claude API (per million tokens). A cache write
  // costs 1.25 times the input (5 minutes). The other APIs are not listed:
  // their prices are not known here, so VSS gives no price for them.
  AI_PRICES : array[0..8] of TAIPrice = (
    (Name : 'claude-fable-5-2'; InUSD : 8; OutUSD : 40; CacheReadUSD : 0.2),
    (Name : 'claude-fable-5-1'; InUSD : 10; OutUSD : 50; CacheReadUSD : 1),
    (Name : 'claude-fable-5'; InUSD : 10; OutUSD : 50; CacheReadUSD : 1),
    (Name : 'claude-opus-5-5'; InUSD : 4; OutUSD : 20; CacheReadUSD : 0.2),
    (Name : 'claude-opus-5'; InUSD : 5; OutUSD : 25; CacheReadUSD : 0.5),
    (Name : 'claude-sonnet-5-5'; InUSD : 2; OutUSD : 10; CacheReadUSD : 0.1),
    (Name : 'claude-sonnet-5'; InUSD : 2; OutUSD : 10; CacheReadUSD : 0.2),
    (Name : 'claude-haiku-5-5'; InUSD : 0.1; OutUSD : 0.5; CacheReadUSD : 0.01),
    (Name : 'claude-haiku-4-5'; InUSD : 1; OutUSD : 5; CacheReadUSD : 0.1));

function AIEstimateCostUSD(const Model : string; var U : TAIUsage) : Boolean;
var i, Best, BestLen : Integer;
    M : string;
begin
  Result := False;
  U.HasCost := False;
  U.CostUSD := 0;
  if not U.Known then
    Exit;
  M := LowerCase(Trim(Model));
  // the longest name that starts the model's name ("claude-opus-5-5" before "claude-opus-5")
  Best := -1;
  BestLen := 0;
  for i := Low(AI_PRICES) to High(AI_PRICES) do
    if StartsText(AI_PRICES[i].Name, M) and (Length(AI_PRICES[i].Name) > BestLen) then
    begin
      Best := i;
      BestLen := Length(AI_PRICES[i].Name);
    end;
  if Best < 0 then
    Exit;
  U.CostUSD := (U.Input * AI_PRICES[Best].InUSD + U.CacheWrite * AI_PRICES[Best].InUSD * 1.25 +
    U.CacheRead * AI_PRICES[Best].CacheReadUSD + U.Output * AI_PRICES[Best].OutUSD) / 1000000;
  U.HasCost := True;
  Result := True;
end;

function TakeLastAIModel : string;
begin
  Result := GLastAIModel;
  GLastAIModel := '';  // a string threadvar is not freed with its thread
end;

function TakeLastAIQuota : string;
begin
  Result := GLastAIQuota;
  GLastAIQuota := '';
end;

// "5 h", "week"... for a quota window given in minutes (Codex).
function QuotaWindowName(Mins : Integer) : string;
begin
  case Mins of
    300 : Result := '5 h';
    1440 : Result := 'day';
    10080 : Result := 'week';
  else
    if (Mins > 0) and (Mins mod 60 = 0) then
      Result := Format('%d h', [Mins div 60])
    else
      Result := Format('%d min', [Mins]);
  end;
end;

// The same for Claude Code's names of windows.
function ClaudeQuotaWindowName(const Key : string) : string;
begin
  if SameText(Key, 'five_hour') then
    Result := '5 h'
  else if SameText(Key, 'seven_day') then
    Result := 'week'
  else if SameText(Key, 'seven_day_opus') then
    Result := 'week (Opus)'
  else if SameText(Key, 'seven_day_sonnet') then
    Result := 'week (Sonnet)'
  else
    Result := StringReplace(Key, '_', ' ', [rfReplaceAll]);
end;

// Claude Code's rate_limit_event: {"rate_limit_info":{"rateLimitType":
// "seven_day","utilization":0.29,"unifiedWindows":{"seven_day":
// {"utilization":0.29,...},...}}}; utilization from 0 to 1.
// FEATURE (0.9.5): one decimal ("week: 4.6 %"), as Claude Code gives it,
// so it can be compared with the Claude app (before: rounded, 4.5 gave 4).
// Always a point: the windows are separated by commas.
function ClaudeQuotaPct(U : Double) : string;
var FS : TFormatSettings;
begin
  FS := TFormatSettings.Invariant;
  Result := FormatFloat('0.0', U * 100, FS) + ' %';
end;

function ClaudeQuotaOfEvent(Ev : TJSONObject) : string;
var Info, Wins, W : TJSONObject;
    i : Integer;
    U : Double;
    Kind : string;
begin
  Result := '';
  if not Ev.TryGetValue<TJSONObject>('rate_limit_info', Info) then
    Exit;
  if Info.TryGetValue<TJSONObject>('unifiedWindows', Wins) then
  begin
    for i := 0 to Wins.Count - 1 do
      if (Wins.Pairs[i].JsonValue is TJSONObject) then
      begin
        W := TJSONObject(Wins.Pairs[i].JsonValue);
        if W.TryGetValue<Double>('utilization', U) then
        begin
          if Result <> '' then
            Result := Result + ', ';
          Result := Result + ClaudeQuotaWindowName(Wins.Pairs[i].JsonString.Value) + ': ' +
            ClaudeQuotaPct(U);
        end;
      end;
  end
  else if Info.TryGetValue<Double>('utilization', U) and Info.TryGetValue<string>('rateLimitType', Kind) then
    Result := ClaudeQuotaWindowName(Kind) + ': ' + ClaudeQuotaPct(U);
end;

// Claude Code's JSON output: "modelUsage" has one entry per model used. Get
// context can also use a small model to read web pages: the one asked for
// (an alias like "opus" is part of its full name) wins, else the one that
// cost the most (the one that read the whole message).
function ClaudeModelOfJSON(Root : TJSONObject; const Asked : string) : string;
var Usage : TJSONObject;
    i : Integer;
    Name, A : string;
    Cost, Best : Double;
begin
  Result := '';
  if not Root.TryGetValue<TJSONObject>('modelUsage', Usage) then
    Exit;
  A := LowerCase(Trim(Asked));
  if Pos('[', A) > 0 then
    A := Trim(Copy(A, 1, Pos('[', A) - 1));
  if A <> '' then
    for i := 0 to Usage.Count - 1 do
      if Pos(A, LowerCase(Usage.Pairs[i].JsonString.Value)) > 0 then
        Exit(Usage.Pairs[i].JsonString.Value);
  Best := -1;
  for i := 0 to Usage.Count - 1 do
  begin
    Name := Usage.Pairs[i].JsonString.Value;
    Cost := 0;
    if Usage.Pairs[i].JsonValue is TJSONObject then
      TJSONObject(Usage.Pairs[i].JsonValue).TryGetValue<Double>('costUSD', Cost);
    if Cost > Best then
    begin
      Best := Cost;
      Result := Name;
    end;
  end;
end;

// FEATURE (0.9.2): {"usage":{"input_tokens":2,"cache_creation_input_tokens":
// 1045,"cache_read_input_tokens":0,"output_tokens":4,...}} into GLastAIUsage.
procedure ClaudeUsageOfJSON(Root : TJSONObject);
var Usage : TJSONObject;
    N : Int64;
begin
  FillChar(GLastAIUsage, SizeOf(GLastAIUsage), 0);
  if not Root.TryGetValue<TJSONObject>('usage', Usage) then
    Exit;
  GLastAIUsage.Known := True;
  if Usage.TryGetValue<Int64>('input_tokens', N) then GLastAIUsage.Input := N;
  if Usage.TryGetValue<Int64>('cache_creation_input_tokens', N) then GLastAIUsage.CacheWrite := N;
  if Usage.TryGetValue<Int64>('cache_read_input_tokens', N) then GLastAIUsage.CacheRead := N;
  if Usage.TryGetValue<Int64>('output_tokens', N) then GLastAIUsage.Output := N;
end;

// FEATURE (0.9.2): codex exec --json writes one JSON per line on its output:
// the tokens are in "turn.completed" ({"usage":{"input_tokens":16693,
// "cached_input_tokens":13952,"cache_write_input_tokens":0,"output_tokens":5}};
// input_tokens counts the cached ones too); an error in "error" or
// "turn.failed". Returns the error message, '' when none.
function CodexJSONEvents(const Output : string) : string;
var Lines : TStringList;
    i : Integer;
    J : TJSONValue;
    Usage, Err : TJSONObject;
    T, Msg : string;
    InTok, Cached, Written, OutTok : Int64;
begin
  Result := '';
  FillChar(GLastAIUsage, SizeOf(GLastAIUsage), 0);
  Lines := TStringList.Create;
  try
    Lines.Text := Output;
    for i := 0 to Lines.Count - 1 do
    begin
      if not Trim(Lines[i]).StartsWith('{') then
        Continue;
      J := TJSONObject.ParseJSONValue(Lines[i]);
      try
        if not (J is TJSONObject) then
          Continue;
        T := TJSONObject(J).GetValue<string>('type', '');
        if (T = 'turn.completed') and TJSONObject(J).TryGetValue<TJSONObject>('usage', Usage) then
        begin
          InTok := 0; Cached := 0; Written := 0; OutTok := 0;
          Usage.TryGetValue<Int64>('input_tokens', InTok);
          Usage.TryGetValue<Int64>('cached_input_tokens', Cached);
          Usage.TryGetValue<Int64>('cache_write_input_tokens', Written);
          Usage.TryGetValue<Int64>('output_tokens', OutTok);
          GLastAIUsage.Known := True;
          if InTok - Cached - Written > 0 then
            Inc(GLastAIUsage.Input, InTok - Cached - Written);
          Inc(GLastAIUsage.CacheRead, Cached);
          Inc(GLastAIUsage.CacheWrite, Written);
          Inc(GLastAIUsage.Output, OutTok);
        end
        else if T = 'error' then
        begin
          Msg := TJSONObject(J).GetValue<string>('message', '');
          if Msg <> '' then
            Result := Msg;
        end
        else if (T = 'turn.failed') and TJSONObject(J).TryGetValue<TJSONObject>('error', Err) then
        begin
          Msg := Err.GetValue<string>('message', '');
          if Msg <> '' then
            Result := Msg;
        end;
      finally
        J.Free;
      end;
    end;
  finally
    Lines.Free;
  end;
end;

// codex exec writes its settings first, between two "--------" lines, one of
// them "model: <name>". Only that part is read: the prompt comes after it.
function CodexModelOfHeader(const Header : string) : string;
var Lines : TStringList;
    i, Dashes : Integer;
    L : string;
begin
  Result := '';
  Lines := TStringList.Create;
  try
    Lines.Text := Header;
    Dashes := 0;
    for i := 0 to Lines.Count - 1 do
    begin
      L := Trim(Lines[i]);
      if (L <> '') and (L = StringOfChar('-', Length(L))) and (Length(L) >= 4) then
      begin
        Inc(Dashes);
        if Dashes >= 2 then
          Break;
      end
      else if (Dashes = 1) and StartsText('model:', L) then
        Exit(Trim(Copy(L, 7, MaxInt)));
    end;
  finally
    Lines.Free;
  end;
end;

// -----------------------------------------------------------------------------

function FindClaudeCode(const Configured : string) : string;
var Candidates : TStringList;
    PathList : TStringList;
    S : string;
    i, j : Integer;
const Names : array[0..1] of string = ('claude.exe', 'claude.cmd');
begin
  Result := '';
  if (Trim(Configured) <> '') and FileExists(Trim(Configured)) then
    Exit(Trim(Configured));
  Candidates := TStringList.Create;
  PathList := TStringList.Create;
  try
    Candidates.Add(IncludeTrailingPathDelimiter(GetEnvironmentVariable('USERPROFILE')) + '.local\bin\claude.exe');
    Candidates.Add(IncludeTrailingPathDelimiter(GetEnvironmentVariable('APPDATA')) + 'npm\claude.cmd');
    PathList.Delimiter := ';';
    PathList.StrictDelimiter := True;
    PathList.DelimitedText := GetEnvironmentVariable('PATH');
    for i := 0 to PathList.Count - 1 do
    begin
      S := Trim(PathList[i]);
      if S = '' then
        Continue;
      for j := Low(Names) to High(Names) do
        Candidates.Add(IncludeTrailingPathDelimiter(S) + Names[j]);
    end;
    for i := 0 to Candidates.Count - 1 do
      if FileExists(Candidates[i]) then
        Exit(Candidates[i]);
  finally
    PathList.Free;
    Candidates.Free;
  end;
end;

// -----------------------------------------------------------------------------

function FindCodex(const Configured : string) : string;
var Candidates, PathList : TStringList;
    S, Newest : string;
    i : Integer;
    SR : TSearchRec;
    NewestTime : TDateTime;
begin
  Result := '';
  if (Trim(Configured) <> '') and FileExists(Trim(Configured)) then
    Exit(Trim(Configured));
  Candidates := TStringList.Create;
  PathList := TStringList.Create;
  try
    // The Codex app keeps its program in a folder per version: the newest.
    S := IncludeTrailingPathDelimiter(GetEnvironmentVariable('LOCALAPPDATA')) + 'OpenAI\Codex\bin\';
    Newest := '';
    NewestTime := 0;
    if FindFirst(S + '*', faDirectory, SR) = 0 then
    begin
      repeat
        if ((SR.Attr and faDirectory) <> 0) and (SR.Name <> '.') and (SR.Name <> '..') and
          FileExists(S + SR.Name + '\codex.exe') and (SR.TimeStamp > NewestTime) then
        begin
          NewestTime := SR.TimeStamp;
          Newest := S + SR.Name + '\codex.exe';
        end;
      until FindNext(SR) <> 0;
      FindClose(SR);
    end;
    if Newest <> '' then
      Candidates.Add(Newest);
    Candidates.Add(IncludeTrailingPathDelimiter(GetEnvironmentVariable('APPDATA')) + 'npm\codex.cmd');
    Candidates.Add(IncludeTrailingPathDelimiter(GetEnvironmentVariable('USERPROFILE')) + '.local\bin\codex.exe');
    PathList.Delimiter := ';';
    PathList.StrictDelimiter := True;
    PathList.DelimitedText := GetEnvironmentVariable('PATH');
    for i := 0 to PathList.Count - 1 do
      if Trim(PathList[i]) <> '' then
      begin
        Candidates.Add(IncludeTrailingPathDelimiter(Trim(PathList[i])) + 'codex.exe');
        Candidates.Add(IncludeTrailingPathDelimiter(Trim(PathList[i])) + 'codex.cmd');
      end;
    for i := 0 to Candidates.Count - 1 do
      if FileExists(Candidates[i]) then
        Exit(Candidates[i]);
  finally
    PathList.Free;
    Candidates.Free;
  end;
end;

// -----------------------------------------------------------------------------

procedure AISetRequestId(Id : Integer);
begin
  GAIRequestId := Id;
end;

procedure AICancelRequest(Id : Integer);
begin
  AtomicExchange(GAICancelledId, Id);
end;

function AIRequestCancelled : Boolean;
begin
  Result := (GAIRequestId > 0) and (GAICancelledId >= GAIRequestId);
end;

function QuoteArg(const S : string) : string;
begin
  // Enough for paths and the fixed options used here (no quote inside).
  Result := '"' + S + '"';
end;

procedure DrainPipe(Pipe : THandle; Stream : TStream);
var Avail, ReadCount : DWORD;
    Buffer : array[0..8191] of Byte;
begin
  while PeekNamedPipe(Pipe, nil, 0, nil, @Avail, nil) and (Avail > 0) do
  begin
    if not ReadFile(Pipe, Buffer, SizeOf(Buffer), ReadCount, nil) or (ReadCount = 0) then
      Break;
    Stream.WriteBuffer(Buffer, ReadCount);
  end;
end;

function StreamText(Stream : TBytesStream) : string;
begin
  Result := Trim(TEncoding.UTF8.GetString(Stream.Bytes, 0, Stream.Size));
end;

// Runs CmdLine in WorkDir, StdinText (UTF-8) on its input, collects its
// output (UTF-8). False on start failure or timeout (ErrorText says which).
function RunWithInput(const CmdLine, WorkDir, StdinText : string;
  TimeoutMs : Cardinal; out ExitCode : Integer; out Output, ErrorText : string) : Boolean;
var SA : TSecurityAttributes;
    InRead, InWrite, OutRead, OutWrite, ErrRead, ErrWrite : THandle;
    SI : TStartupInfo;
    PI : TProcessInformation;
    Cmd : string;
    InBytes : TBytes;
    Written, Code, W : DWORD;
    OutStream, ErrStream : TBytesStream;
    StartTick : UInt64;
    Job : THandle;
    JobInfo : TJobObjectExtendedLimitInformation;

  // the program and everything it started (cmd.exe -> node.exe...)
  procedure KillAll;
  begin
    if Job <> 0 then
      TerminateJobObject(Job, 1)
    else
      TerminateProcess(PI.hProcess, 1);
    WaitForSingleObject(PI.hProcess, 5000);
  end;

begin
  Result := False;
  ExitCode := -1;
  Job := 0;
  Output := '';
  ErrorText := '';
  SA.nLength := SizeOf(SA);
  SA.lpSecurityDescriptor := nil;
  SA.bInheritHandle := True;
  InRead := 0; InWrite := 0; OutRead := 0; OutWrite := 0; ErrRead := 0; ErrWrite := 0;
  OutStream := TBytesStream.Create;
  ErrStream := TBytesStream.Create;
  try
    if not CreatePipe(InRead, InWrite, @SA, 0) or
       not CreatePipe(OutRead, OutWrite, @SA, 0) or
       not CreatePipe(ErrRead, ErrWrite, @SA, 0) then
    begin
      ErrorText := SysErrorMessage(GetLastError);
      Exit;
    end;
    // Only the child's ends are inherited.
    SetHandleInformation(InWrite, HANDLE_FLAG_INHERIT, 0);
    SetHandleInformation(OutRead, HANDLE_FLAG_INHERIT, 0);
    SetHandleInformation(ErrRead, HANDLE_FLAG_INHERIT, 0);

    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESTDHANDLES or STARTF_USESHOWWINDOW;
    SI.wShowWindow := SW_HIDE;
    SI.hStdInput := InRead;
    SI.hStdOutput := OutWrite;
    SI.hStdError := ErrWrite;
    FillChar(PI, SizeOf(PI), 0);
    Cmd := CmdLine;
    UniqueString(Cmd);
    // FEATURE (0.9.4): in a job, so that a stop or a timeout ends the whole
    // tree (killing cmd.exe alone left node.exe running)
    Job := CreateJobObject(nil, nil);
    if Job <> 0 then
    begin
      FillChar(JobInfo, SizeOf(JobInfo), 0);
      JobInfo.BasicLimitInformation.LimitFlags := JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
      if not SetInformationJobObject(Job, JobObjectExtendedLimitInformation, @JobInfo, SizeOf(JobInfo)) then
      begin
        CloseHandle(Job);
        Job := 0;
      end;
    end;
    if not CreateProcess(nil, PChar(Cmd), nil, nil, True, CREATE_NO_WINDOW or CREATE_SUSPENDED,
      nil, PChar(WorkDir), SI, PI) then
    begin
      ErrorText := SysErrorMessage(GetLastError);
      Exit;
    end;
    if (Job <> 0) and not AssignProcessToJobObject(Job, PI.hProcess) then
    begin
      CloseHandle(Job);
      Job := 0;
    end;
    ResumeThread(PI.hThread);
    CloseHandle(InRead); InRead := 0;
    CloseHandle(OutWrite); OutWrite := 0;
    CloseHandle(ErrWrite); ErrWrite := 0;
    try
      // The prompt, then end of input. Written in one go (small text); the
      // output is drained while waiting, so the child never blocks on it.
      InBytes := TEncoding.UTF8.GetBytes(StdinText);
      if Length(InBytes) > 0 then
        WriteFile(InWrite, InBytes[0], Length(InBytes), Written, nil);
      CloseHandle(InWrite); InWrite := 0;

      StartTick := GetTickCount64;
      while True do
      begin
        DrainPipe(OutRead, OutStream);
        DrainPipe(ErrRead, ErrStream);
        W := WaitForSingleObject(PI.hProcess, 50);
        if W = WAIT_OBJECT_0 then
          Break;
        // FEATURE (0.9.4): "Stop now"
        if AIRequestCancelled then
        begin
          KillAll;
          ErrorText := AI_STOPPED_TEXT;
          Exit;
        end;
        if (W = WAIT_FAILED) or (GetTickCount64 - StartTick > TimeoutMs) then
        begin
          KillAll;
          ErrorText := Format('No answer after %d s.', [TimeoutMs div 1000]);
          Exit;
        end;
      end;
      DrainPipe(OutRead, OutStream);
      DrainPipe(ErrRead, ErrStream);
      Code := 0;
      if GetExitCodeProcess(PI.hProcess, Code) then
        ExitCode := Integer(Code);
      Output := StreamText(OutStream);
      ErrorText := StreamText(ErrStream);
      Result := True;
    finally
      CloseHandle(PI.hThread);
      CloseHandle(PI.hProcess);
    end;
  finally
    if InRead <> 0 then CloseHandle(InRead);
    if InWrite <> 0 then CloseHandle(InWrite);
    if OutRead <> 0 then CloseHandle(OutRead);
    if OutWrite <> 0 then CloseHandle(OutWrite);
    if ErrRead <> 0 then CloseHandle(ErrRead);
    if ErrWrite <> 0 then CloseHandle(ErrWrite);
    // what the program left running is ended with the job
    if Job <> 0 then CloseHandle(Job);
    OutStream.Free;
    ErrStream.Free;
  end;
end;

// -----------------------------------------------------------------------------

// The stream of Claude Code (one JSON per line): the line "result" (handled
// as the whole output was before), the quota from the rate_limit_event lines
// into GLastAIQuota. No JSON line at all (an old Claude Code, an error
// before it started): the output as it is. JSON lines but no result: ''.
function ClaudeStreamResult(const Output : string) : string;
var Lines : TStringList;
    i : Integer;
    J : TJSONValue;
    AnyJSON : Boolean;
    T, Q : string;
begin
  Result := '';
  AnyJSON := False;
  Lines := TStringList.Create;
  try
    Lines.Text := Output;
    for i := 0 to Lines.Count - 1 do
    begin
      if not Trim(Lines[i]).StartsWith('{') then
        Continue;
      J := TJSONObject.ParseJSONValue(Lines[i]);
      try
        if J is TJSONObject then
        begin
          AnyJSON := True;
          T := TJSONObject(J).GetValue<string>('type', '');
          if T = 'result' then
            Result := Trim(Lines[i])
          else if T = 'rate_limit_event' then
          begin
            Q := ClaudeQuotaOfEvent(TJSONObject(J));
            if Q <> '' then
              GLastAIQuota := Q;
          end;
        end;
      finally
        J.Free;
      end;
    end;
  finally
    Lines.Free;
  end;
  if not AnyJSON then
    Result := Output;
end;

// -----------------------------------------------------------------------------

function RunClaudeCode(const Exe, Model, Effort, SystemPrompt, Prompt : string;
  AllowWeb : Boolean; TimeoutMs : Cardinal; out Answer, ErrorText : string) : Boolean;
var WorkDir, PromptFile, CmdLine, Output, Res : string;
    ExitCode : Integer;
    J : TJSONValue;
    IsError : Boolean;
begin
  if not AIAllowClaudeCode then
  begin
    Answer := '';
    ErrorText := AI_OFF_TEXT;
    Exit(False);
  end;
  Result := False;
  Answer := '';
  ErrorText := '';
  GLastAIModel := '';
  FillChar(GLastAIUsage, SizeOf(GLastAIUsage), 0);
  if (Exe = '') or not FileExists(Exe) then
  begin
    ErrorText := 'Claude Code was not found. Install it (claude.com/claude-code), sign in once in a terminal ("claude"), or set its path in Preferences.';
    Exit;
  end;
  // An empty folder of its own: no project file, no CLAUDE.md of a project.
  WorkDir := IncludeTrailingPathDelimiter(TPath.GetTempPath) + 'VisualSubSync-AI\';
  ForceDirectories(WorkDir);
  PromptFile := WorkDir + 'system-prompt.txt';
  TFile.WriteAllText(PromptFile, SystemPrompt, TEncoding.UTF8);

  CmdLine := QuoteArg(Exe) + ' -p';
  // No tool at all, except web search and reading web pages when asked
  // (Get context): nothing on the PC.
  if AllowWeb then
    CmdLine := CmdLine + ' --tools "WebSearch,WebFetch" --allowedTools "WebSearch,WebFetch"'
  else
    CmdLine := CmdLine + ' --tools ""';
  CmdLine := CmdLine +
    ' --strict-mcp-config' +           // no MCP server (none given)
    ' --no-session-persistence' +      // nothing kept
    ' --disable-slash-commands' +
    // FEATURE: JSON, which says which model answered ("modelUsage"); as a
    // stream (one JSON per line), which also gives the quota of the account
    // (rate_limit_event). The line "result" is the answer.
    ' --output-format stream-json --verbose' +
    ' --system-prompt-file ' + QuoteArg(PromptFile);
  if Trim(Model) <> '' then
    CmdLine := CmdLine + ' --model ' + QuoteArg(Trim(Model));
  if Trim(Effort) <> '' then
    CmdLine := CmdLine + ' --effort ' + Trim(Effort);
  if SameText(ExtractFileExt(Exe), '.cmd') or SameText(ExtractFileExt(Exe), '.bat') then
    CmdLine := 'cmd.exe /d /s /c "' + CmdLine + '"';

  if not RunWithInput(CmdLine, WorkDir, Prompt, TimeoutMs, ExitCode, Output, ErrorText) then
    Exit;
  GLastAIQuota := '';
  Output := ClaudeStreamResult(Output);
  // {"type":"result","is_error":false,"result":"<the answer>",
  //  "modelUsage":{"claude-opus-5-5":{...}},...}; on an error, "result" is
  // the message. Not JSON (an old Claude Code): the text as it is.
  J := TJSONObject.ParseJSONValue(Output);
  try
    if (J is TJSONObject) and (TJSONObject(J).GetValue('result') <> nil) then
    begin
      IsError := TJSONObject(J).GetValue<Boolean>('is_error', False);
      Res := '';
      if TJSONObject(J).GetValue('result') is TJSONString then
        Res := TJSONObject(J).GetValue<string>('result', '');
      if IsError or (ExitCode <> 0) then
      begin
        if Trim(Res) <> '' then
          ErrorText := Trim(Res);
        if ErrorText = '' then
          ErrorText := Format('Claude Code stopped with code %d.', [ExitCode]);
        Exit;
      end;
      GLastAIModel := ClaudeModelOfJSON(TJSONObject(J), Model);
      // FEATURE (0.9.2): the tokens ("usage" of the result line)
      ClaudeUsageOfJSON(TJSONObject(J));
      Output := Trim(Res);
    end;
  finally
    J.Free;
  end;
  if ExitCode <> 0 then
  begin
    if ErrorText = '' then
      ErrorText := Output;
    if ErrorText = '' then
      ErrorText := Format('Claude Code stopped with code %d.', [ExitCode]);
    GLastAIModel := '';
    Exit;
  end;
  Answer := Output;
  ErrorText := '';
  Result := Answer <> '';
  if not Result then
  begin
    ErrorText := 'Claude Code gave no answer.';
    GLastAIModel := '';
  end;
end;

// -----------------------------------------------------------------------------

function RunCodex(const Exe, Model, Effort, SystemPrompt, Prompt : string;
  AllowWeb : Boolean; TimeoutMs : Cardinal; out Answer, ErrorText : string) : Boolean;
var WorkDir, AnswerFile, CmdLine, Output, JsonErr : string;
    ExitCode : Integer;
begin
  if not AIAllowCodex then
  begin
    Answer := '';
    ErrorText := AI_OFF_TEXT;
    Exit(False);
  end;
  Result := False;
  Answer := '';
  ErrorText := '';
  GLastAIModel := '';
  if (Exe = '') or not FileExists(Exe) then
  begin
    ErrorText := 'Codex was not found. Install the Codex app (or "npm install -g @openai/codex"), sign in with your ChatGPT account, or set its path in Preferences.';
    Exit;
  end;
  // An empty folder of its own, read-only for Codex: it can't change
  // anything, and finds no project there.
  WorkDir := IncludeTrailingPathDelimiter(TPath.GetTempPath) + 'VisualSubSync-AI\codex\';
  ForceDirectories(WorkDir);
  AnswerFile := WorkDir + 'answer.txt';
  if FileExists(AnswerFile) then
    DeleteFile(AnswerFile);

  CmdLine := QuoteArg(Exe);
  if AllowWeb then
    CmdLine := CmdLine + ' --search';  // web search (Get context)
  CmdLine := CmdLine + ' exec' +
    ' --ephemeral' +                   // nothing kept
    ' --skip-git-repo-check' +
    ' --ignore-user-config' +          // not the user's own Codex settings
    ' --ignore-rules' +
    ' --sandbox read-only' +
    ' --color never' +
    // FEATURE (0.9.2): events as JSON on the output, for the tokens used
    ' --json' +
    ' --cd ' + QuoteArg(ExcludeTrailingPathDelimiter(WorkDir)) +
    ' --output-last-message ' + QuoteArg(AnswerFile);
  if Trim(Model) <> '' then
    CmdLine := CmdLine + ' --model ' + QuoteArg(Trim(Model));
  if Trim(Effort) <> '' then
    CmdLine := CmdLine + ' -c model_reasoning_effort=' + Trim(Effort);
  CmdLine := CmdLine + ' -';           // the prompt comes on stdin
  if SameText(ExtractFileExt(Exe), '.cmd') or SameText(ExtractFileExt(Exe), '.bat') then
    CmdLine := 'cmd.exe /d /s /c "' + CmdLine + '"';

  // codex exec has no system prompt option: the instructions come first.
  if not RunWithInput(CmdLine, WorkDir, SystemPrompt + #10#10 + Prompt, TimeoutMs, ExitCode,
    Output, ErrorText) then
    Exit;
  if FileExists(AnswerFile) then
    Answer := Trim(TFile.ReadAllText(AnswerFile, TEncoding.UTF8));
  // FEATURE (0.9.2): the tokens and the errors, from the JSON events
  JsonErr := CodexJSONEvents(Output);
  // FEATURE: the model, from the header codex exec writes on stderr (not
  // written with --json: then the model asked, if one was).
  if Answer <> '' then
  begin
    GLastAIModel := CodexModelOfHeader(ErrorText);
    if GLastAIModel = '' then
      GLastAIModel := Trim(Model);
  end;
  if (ExitCode <> 0) or (Answer = '') then
  begin
    if JsonErr <> '' then
      ErrorText := Trim(JsonErr + #13#10 + ErrorText);
    if ErrorText = '' then
      ErrorText := Output;
    if ErrorText = '' then
      ErrorText := Format('Codex stopped with code %d and gave no answer.', [ExitCode]);
    Answer := '';
    GLastAIModel := '';
    Exit;
  end;
  ErrorText := '';
  Result := True;
end;

// -----------------------------------------------------------------------------

function WrapCmd(const Exe, Args : string) : string;
begin
  Result := QuoteArg(Exe) + Args;
  if SameText(ExtractFileExt(Exe), '.cmd') or SameText(ExtractFileExt(Exe), '.bat') then
    Result := 'cmd.exe /d /s /c "' + Result + '"';
end;

// codex app-server speaks JSON-RPC, one JSON per line, and stops at the end
// of its input: the three requests are written, the input is kept open until
// the answer to the last one comes (half a second), then it is stopped.
function CodexQuota(const Exe : string) : string;
const
  REQUESTS = '{"method":"initialize","id":0,"params":{"clientInfo":{"name":"VisualSubSync",' +
    '"version":"1"}}}'#10'{"method":"initialized"}'#10'{"method":"account/rateLimits/read","id":1}'#10;
var SA : TSecurityAttributes;
    InRead, InWrite, OutRead, OutWrite : THandle;
    SI : TStartupInfo;
    PI : TProcessInformation;
    Cmd, Text, Line, Part : string;
    InBytes : TBytes;
    Written : DWORD;
    OutStream : TBytesStream;
    StartTick : UInt64;
    Lines : TStringList;
    i : Integer;
    J : TJSONValue;
    RL, W : TJSONObject;
    Pct : Double;
    Mins : Integer;
    Found : Boolean;
begin
  if not AIAllowCodex then
    Exit('');
  Result := '';
  if (Exe = '') or not FileExists(Exe) then
    Exit;
  SA.nLength := SizeOf(SA);
  SA.lpSecurityDescriptor := nil;
  SA.bInheritHandle := True;
  InRead := 0; InWrite := 0; OutRead := 0; OutWrite := 0;
  OutStream := TBytesStream.Create;
  Lines := TStringList.Create;
  try
    if not CreatePipe(InRead, InWrite, @SA, 0) or not CreatePipe(OutRead, OutWrite, @SA, 0) then
      Exit;
    SetHandleInformation(InWrite, HANDLE_FLAG_INHERIT, 0);
    SetHandleInformation(OutRead, HANDLE_FLAG_INHERIT, 0);
    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESTDHANDLES or STARTF_USESHOWWINDOW;
    SI.wShowWindow := SW_HIDE;
    SI.hStdInput := InRead;
    SI.hStdOutput := OutWrite;
    SI.hStdError := OutWrite;
    FillChar(PI, SizeOf(PI), 0);
    Cmd := WrapCmd(Exe, ' app-server');
    UniqueString(Cmd);
    if not CreateProcess(nil, PChar(Cmd), nil, nil, True, CREATE_NO_WINDOW, nil,
      PChar(TPath.GetTempPath), SI, PI) then
      Exit;
    CloseHandle(InRead); InRead := 0;
    CloseHandle(OutWrite); OutWrite := 0;
    Text := '';
    try
      InBytes := TEncoding.UTF8.GetBytes(REQUESTS);
      WriteFile(InWrite, InBytes[0], Length(InBytes), Written, nil);
      Found := False;
      StartTick := GetTickCount64;
      // the answer to the last request, up to the end of its line
      while GetTickCount64 - StartTick < 10000 do
      begin
        DrainPipe(OutRead, OutStream);
        Text := TEncoding.UTF8.GetString(OutStream.Bytes, 0, OutStream.Size);
        if Pos('"id":1,', Text) > 0 then
        begin
          Part := Copy(Text, Pos('"id":1,', Text), MaxInt);
          if Pos(#10, Part) > 0 then
          begin
            Found := True;
            Break;
          end;
        end;
        if WaitForSingleObject(PI.hProcess, 30) = WAIT_OBJECT_0 then
        begin
          DrainPipe(OutRead, OutStream);
          Text := TEncoding.UTF8.GetString(OutStream.Bytes, 0, OutStream.Size);
          Found := Pos('"id":1,', Text) > 0;
          Break;
        end;
      end;
    finally
      TerminateProcess(PI.hProcess, 0);
      WaitForSingleObject(PI.hProcess, 3000);
      CloseHandle(PI.hThread);
      CloseHandle(PI.hProcess);
    end;
    if not Found then
      Exit;
    Lines.Text := Text;
    for i := 0 to Lines.Count - 1 do
    begin
      Line := Trim(Lines[i]);
      if Pos('"id":1,', Line) = 0 then
        Continue;
      J := TJSONObject.ParseJSONValue(Line);
      try
        if (J is TJSONObject) and TJSONObject(J).TryGetValue<TJSONObject>('result.rateLimits', RL) then
        begin
          for Part in TArray<string>.Create('primary', 'secondary') do
            if RL.TryGetValue<TJSONObject>(Part, W) and W.TryGetValue<Double>('usedPercent', Pct) then
            begin
              Mins := W.GetValue<Integer>('windowDurationMins', 0);
              if Result <> '' then
                Result := Result + ', ';
              Result := Result + Format('%s: %d %%', [QuotaWindowName(Mins), Round(Pct)]);
            end;
        end;
      finally
        J.Free;
      end;
      Break;
    end;
  finally
    if InRead <> 0 then CloseHandle(InRead);
    if InWrite <> 0 then CloseHandle(InWrite);
    if OutRead <> 0 then CloseHandle(OutRead);
    if OutWrite <> 0 then CloseHandle(OutWrite);
    Lines.Free;
    OutStream.Free;
  end;
end;

function AIAccountStatus(const Exe : string; IsCodex : Boolean; out SignedIn : Boolean) : string;
var Output, Err, Email, Plan : string;
    ExitCode : Integer;
    J : TJSONValue;
begin
  SignedIn := False;
  if (IsCodex and not AIAllowCodex) or ((not IsCodex) and not AIAllowClaudeCode) then
    Exit('Not enabled');
  SignedIn := False;
  if (Exe = '') or not FileExists(Exe) then
    Exit('Program not found');
  if IsCodex then
  begin
    if not RunWithInput(WrapCmd(Exe, ' login status'), ExtractFilePath(Exe), '', 30000,
      ExitCode, Output, Err) then
      Exit('Could not ask: ' + Err);
    Output := Trim(Output + ' ' + Err);
    SignedIn := (Pos('logged in', LowerCase(Output)) > 0) and (Pos('not logged in', LowerCase(Output)) = 0);
    if SignedIn then
      Result := 'Signed in (' + Output + ')'
    else
      Result := 'Not signed in';
    Exit;
  end;
  if not RunWithInput(WrapCmd(Exe, ' auth status'), ExtractFilePath(Exe), '', 30000,
    ExitCode, Output, Err) then
    Exit('Could not ask: ' + Err);
  J := TJSONObject.ParseJSONValue(Output);
  try
    if J is TJSONObject then
    begin
      SignedIn := TJSONObject(J).GetValue<Boolean>('loggedIn', False);
      Email := TJSONObject(J).GetValue<string>('email', '');
      Plan := TJSONObject(J).GetValue<string>('subscriptionType', '');
      if SignedIn then
      begin
        Result := 'Signed in';
        if Email <> '' then
          Result := Result + ': ' + Email;
        if Plan <> '' then
          Result := Result + ' (' + Plan + ')';
      end
      else
        Result := 'Not signed in';
    end
    else
      Result := 'Not signed in (' + Trim(Output + ' ' + Err) + ')';
  finally
    J.Free;
  end;
end;

function AISignInCommand(const Exe : string; IsCodex : Boolean) : string;
begin
  if IsCodex then
    Result := QuoteArg(Exe) + ' login'
  else
    Result := QuoteArg(Exe) + ' auth login';
end;

function CodexModels : TArray<string>;
var Home, FileName : string;
    J : TJSONValue;
    Arr : TJSONArray;
    i : Integer;
begin
  if not AIAllowCodex then
    Exit(nil);
  Result := nil;
  Home := GetEnvironmentVariable('CODEX_HOME');
  if Home = '' then
    Home := IncludeTrailingPathDelimiter(GetEnvironmentVariable('USERPROFILE')) + '.codex';
  FileName := IncludeTrailingPathDelimiter(Home) + 'models_cache.json';
  if not FileExists(FileName) then
    Exit;
  try
    J := TJSONObject.ParseJSONValue(TFile.ReadAllText(FileName, TEncoding.UTF8));
  except
    Exit;
  end;
  try
    if (J is TJSONObject) and (TJSONObject(J).GetValue('models') is TJSONArray) then
    begin
      Arr := TJSONArray(TJSONObject(J).GetValue('models'));
      for i := 0 to Arr.Count - 1 do
        if (Arr.Items[i] is TJSONObject) and
          (TJSONObject(Arr.Items[i]).GetValue<string>('visibility', 'list') = 'list') and
          (TJSONObject(Arr.Items[i]).GetValue<string>('slug', '') <> '') then
          Result := Result + [TJSONObject(Arr.Items[i]).GetValue<string>('slug', '')];
    end;
  finally
    J.Free;
  end;
end;

// -----------------------------------------------------------------------------

function IsAIAPIURL(const BaseURL : string) : Boolean;
var i : Integer;
    U : string;
begin
  U := LowerCase(Trim(BaseURL));
  while (U <> '') and (U[Length(U)] = '/') do
    Delete(U, Length(U), 1);
  for i := Low(AI_API_URL) to High(AI_API_URL) do
    if U = LowerCase(AI_API_URL[i]) then
      Exit(True);
  Result := False;
end;

function RunOpenAICompatible(const BaseURL, APIKey, Model, SystemPrompt,
  Prompt : string; TimeoutMs : Integer; out Answer, ErrorText : string;
  SendTemperature : Boolean; MaxTokens : Integer) : Boolean;
var Client : THTTPClient;
    Body, Msgs, Msg : TJSONObject;
    MsgArray : TJSONArray;
    Source : TStringStream;
    Response : IHTTPResponse;
    Reply : TJSONValue;
    Choices : TJSONArray;
    Headers : TNetHeaders;
    URL, ReplyModel : string;
    UsageObj : TJSONObject;
    PTok, CTok, Cached : Int64;
begin
  if (IsAIAPIURL(BaseURL) and not AIAllowAPIKeys) or ((not IsAIAPIURL(BaseURL)) and not AIAllowServer) then
  begin
    Answer := '';
    ErrorText := AI_OFF_TEXT;
    Exit(False);
  end;
  Result := False;
  Answer := '';
  ErrorText := '';
  GLastAIModel := '';
  ReplyModel := '';
  if Trim(BaseURL) = '' then
  begin
    ErrorText := 'No server address is set (Preferences).';
    Exit;
  end;
  URL := Trim(BaseURL);
  while EndsText('/', URL) do
    Delete(URL, Length(URL), 1);
  URL := URL + '/chat/completions';

  Body := TJSONObject.Create;
  try
    Body.AddPair('model', Trim(Model));
    MsgArray := TJSONArray.Create;
    Msg := TJSONObject.Create;
    Msg.AddPair('role', 'system');
    Msg.AddPair('content', SystemPrompt);
    MsgArray.AddElement(Msg);
    Msgs := TJSONObject.Create;
    Msgs.AddPair('role', 'user');
    Msgs.AddPair('content', Prompt);
    MsgArray.AddElement(Msgs);
    Body.AddPair('messages', MsgArray);
    // OpenAI's reasoning models refuse a temperature; Claude wants max_tokens.
    if SendTemperature then
      Body.AddPair('temperature', TJSONNumber.Create(0.3));
    if MaxTokens > 0 then
      Body.AddPair('max_tokens', TJSONNumber.Create(MaxTokens));
    Body.AddPair('stream', TJSONBool.Create(False));

    Source := TStringStream.Create(Body.ToJSON, TEncoding.UTF8);
    Client := THTTPClient.Create;
    try
      Client.ConnectionTimeout := 15000;
      Client.ResponseTimeout := TimeoutMs;
      Client.ContentType := 'application/json';
      SetLength(Headers, 0);
      if Trim(APIKey) <> '' then
        Headers := [TNameValuePair.Create('Authorization', 'Bearer ' + Trim(APIKey))];
      try
        Response := Client.Post(URL, Source, nil, Headers);
      except
        on E : Exception do
        begin
          ErrorText := 'No connection to ' + URL + ': ' + E.Message;
          Exit;
        end;
      end;
      if Response.StatusCode <> 200 then
      begin
        ErrorText := Format('%s answered %d: %s', [URL, Response.StatusCode,
          Copy(Response.ContentAsString(TEncoding.UTF8), 1, 500)]);
        // The usual one with a local server: the model was loaded with a
        // short context, too short for the whole VO of Get context.
        if ContainsText(Response.ContentAsString(TEncoding.UTF8), 'context length') or
           ContainsText(Response.ContentAsString(TEncoding.UTF8), 'context window') or
           ContainsText(Response.ContentAsString(TEncoding.UTF8), 'overflow') or
           ContainsText(Response.ContentAsString(TEncoding.UTF8), 'n_ctx') then
          ErrorText := ErrorText + #13#10#13#10 + 'The message is longer than the context ' +
            'length the model was loaded with. Load the model with a longer context ' +
            '(Get context on a whole episode needs about 40000 tokens: 65536 in LM Studio ' +
            'or Ollama) and ask again.';
        Exit;
      end;
      Reply := TJSONObject.ParseJSONValue(Response.ContentAsString(TEncoding.UTF8));
      try
        if (Reply is TJSONObject) and
           TJSONObject(Reply).TryGetValue<TJSONArray>('choices', Choices) and
           (Choices.Count > 0) then
          Choices.Items[0].TryGetValue<string>('message.content', Answer);
        // FEATURE: the exact model, as the server names it.
        if Reply is TJSONObject then
          TJSONObject(Reply).TryGetValue<string>('model', ReplyModel);
        // FEATURE (0.9.2): the tokens: {"usage":{"prompt_tokens":..,
        // "completion_tokens":..,"prompt_tokens_details":{"cached_tokens":..}}}
        FillChar(GLastAIUsage, SizeOf(GLastAIUsage), 0);
        if (Reply is TJSONObject) and TJSONObject(Reply).TryGetValue<TJSONObject>('usage', UsageObj) then
        begin
          PTok := 0; CTok := 0; Cached := 0;
          UsageObj.TryGetValue<Int64>('prompt_tokens', PTok);
          UsageObj.TryGetValue<Int64>('completion_tokens', CTok);
          UsageObj.TryGetValue<Int64>('prompt_tokens_details.cached_tokens', Cached);
          GLastAIUsage.Known := True;
          if PTok > Cached then
            GLastAIUsage.Input := PTok - Cached;
          GLastAIUsage.CacheRead := Cached;
          GLastAIUsage.Output := CTok;
        end;
      finally
        Reply.Free;
      end;
      Answer := Trim(Answer);
      // A reasoning model whose server does not separate its thinking
      // gives it first, between <think> and </think>: keep the answer only.
      if StartsText('<think>', Answer) and (Pos('</think>', Answer) > 0) then
        Answer := Trim(Copy(Answer, Pos('</think>', Answer) + Length('</think>'), MaxInt));
      Result := Answer <> '';
      if not Result then
        ErrorText := 'The server gave no answer.'
      else if Trim(ReplyModel) <> '' then
        GLastAIModel := Trim(ReplyModel)
      else
        GLastAIModel := Trim(Model);
    finally
      Client.Free;
      Source.Free;
    end;
  finally
    Body.Free;
  end;
end;

// -----------------------------------------------------------------------------

function ParseAIProposals(const Answer : string) : TArray<string>;
var Lines : TStringList;
    i, p : Integer;
    S : string;
begin
  Result := nil;
  Lines := TStringList.Create;
  try
    Lines.Text := Answer;
    for i := 0 to Lines.Count - 1 do
    begin
      S := Trim(Lines[i]);
      if S = '' then
        Continue;
      // "1." "1)" "12 -"
      p := 1;
      while (p <= Length(S)) and CharInSet(S[p], ['0'..'9']) do
        Inc(p);
      if (p > 1) and (p <= Length(S)) and CharInSet(S[p], ['.', ')', ':', '-']) then
        S := Trim(Copy(S, p + 1, MaxInt))
      else if (Length(S) > 1) and CharInSet(S[1], ['-', '*', #$2022]) and (S[2] = ' ') then
        S := Trim(Copy(S, 3, MaxInt));
      // Surrounding quotes
      if (Length(S) >= 2) and (((S[1] = '"') and (S[Length(S)] = '"')) or
        ((S[1] = #$201C) and (S[Length(S)] = #$201D)) or
        ((S[1] = #$AB) and (S[Length(S)] = #$BB))) then
        S := Trim(Copy(S, 2, Length(S) - 2));
      if (S = '') or SameText(S, 'OK') or SameText(S, 'OK.') then
        Continue;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := S;
    end;
  finally
    Lines.Free;
  end;
end;

end.
