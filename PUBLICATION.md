# Verify ACE VR Pulse 4.3.22

**Windows x64** · `ACE-VR-Pulse-4.3.22-win-x64.zip` · 43,594,815 bytes

ZIP SHA-256: `b9683da0b2a74e86f2804ca219bf76108af44b8c38d51444ae3e4943ded8b2a5`

RSA public key fingerprint (SHA-256 of DER SubjectPublicKeyInfo): `5139637f6e8b416abb0c66cfba0e56650953d15dfc29e3874ce8556f52467296`

## Before running Pulse

Download the Windows ZIP, **SHA256SUMS.txt** and **SHA256SUMS.txt.sig** from the [official release](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v4.3.22) into one folder. Get [Verify-Pulse.ps1](Verify-Pulse.ps1) from this repository, not from an unverified archive. It contains the public key and makes no network requests. Run it from that folder:

```powershell
.\Verify-Pulse.ps1 -Folder .
```

If scripts are restricted, do not disable Windows protections. To check the ZIP alone, compare this result with the SHA-256 above:

```powershell
Get-FileHash -LiteralPath .\ACE-VR-Pulse-4.3.22-win-x64.zip -Algorithm SHA256
```

Alternatively, use OpenSSL with the [public key](Pulse-public.pem):

```text
openssl dgst -sha256 -verify Pulse-public.pem -signature SHA256SUMS.txt.sig SHA256SUMS.txt
```

Then compare the ZIP digest with the signed list. This is a detached signature, not Authenticode. Windows may show an unknown publisher. Do not bypass security warnings.

## In-app updates and diagnostic data

The Windows app checks the public GitHub releases API on startup and refresh. Only the user initiates an update. Pulse verifies the RSA signature using the embedded public key, checks the exact versioned ZIP digest, installs side by side under `%LOCALAPPDATA%\ACE_VR_Kit\updates` and runs the new package's integrity check. To start the older version explicitly, run its executable with the `dashboard` argument.

Beta collection is opt-in. The local file `%LOCALAPPDATA%\ACE_VR_Kit\pulse\beta-sessions.log` retains up to five sessions. Export creates a separate JSON text file. It can reveal hardware and session timestamps. Review it before sharing. Turning off collection does not erase existing records or disable separate recovery, FPS and learning files. No beta data is sent to GitHub by Pulse.

## DLSS SR downloads

The signed Pulse ZIP does not contain NVIDIA SR binaries. Compatible managed DLSS stereo launches default to SR 3.8.10. On first use, a missing version is downloaded from dlss-swapper-downloads.beeradmoore.com. The server receives the IP address and requested archive name. Pulse checks pinned SHA-256 digests for the archive and DLL and verifies the NVIDIA signature. It stores a local cache, backs up the installed SR file and restores it on exit. A conflicting external change is not overwritten. Use **Restore session** after interruption. To avoid SR downloads and changes, [select the installed game DLL](docs/first-run.md#dlss-sr) before launch.

## Scope and privacy

When available, a local fingerprint of the server identifier and initial weather helps compare trials. The fingerprint is not part of the manual beta export. Pulse cannot measure actual sunlight from these fields.

Pulse checks packaged file sizes and hashes against an embedded manifest at startup. Verify the ZIP first: a modified launcher is not a trusted verifier. These checks cannot protect against simultaneous replacement of all trusted references.

The Windows package includes compiled code and embedded PowerShell orchestration, not the original Pulse development tree. It excludes player profiles, backups, logs, learning history, Steam IDs, private keys, game files and replacement NVIDIA DLLs. Cheeky's initial configuration omits machine-specific eye calibration. Local reports can contain paths; redact them before sharing.

[Third-party components](THIRD_PARTY_NOTICES.md) retain their licenses. No frame rate, compatibility or absolute tamper resistance is guaranteed. Extract updates into a new folder. [Previous version: 4.3.21](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v4.3.21).
