VisualSubSync 2.0.0.0 - Source Code Requirements
================================================

Build Environment
-----------------
This version is built with:
- Delphi 12.1 (RAD Studio 12)
- Windows SDK (latest)

Third-Party Components Required
-------------------------------

1. Virtual Treeview (Mike Lischke)
   - Website: http://www.soft-gems.net/
   - Purpose: Advanced tree/list component for UI
   - License: Check component documentation

2. TNT Unicode (Troy Wolbrink)
   - Website: http://www.tntware.com/delphicontrols/unicode/
   - Purpose: Unicode string handling for Delphi
   - License: Check component documentation

3. JavaScript Engine (Mozilla SpiderMonkey)
   - Used for JavaScript-based QC plugins
   - Pre-compiled DLL: js3215R.dll (included in deployment)

4. libhunspell (spell-checking library)
   - Included as: libhunspell.dll
   - Dictionaries in: dict/ folder

5. MediaInfo Library
   - Included as: MediaInfo.dll
   - Purpose: Media file information extraction

6. LAV Filters (optional, for improved codec support)
   - Deployment folder: codecLav/
   - Optional installation via batch scripts

Building from Source
--------------------

Prerequisites:
1. Install Delphi 12.1
2. Obtain and install the components listed above
3. Add component paths to Delphi library search paths
4. Open VisualSubSyncEnh.dproj (the main project file)

Compilation:
1. Build > Compile All
2. Output: Win32\Debug\VisualSubSyncEnh.exe (or Release variant)

Note: Source code is available upon request from fansubbers.gr.
Contact: [contact email]

Project Structure
-----------------
- *.pas / *.dfm: Delphi source files (units and forms)
- vss-innosetup/: Inno Setup installer configuration
- jsplugin/: JavaScript-based QC plugins
- dict/: Spell-check dictionaries
- Resources/: UI resources and assets
- ThirdParty/: Third-party library headers
- WavWriter/: C++ WAV extraction utility
- VistaAltFixD7/: Windows Vista compatibility components

For detailed source code access or build assistance, contact:
https://www.fansubbers.gr
