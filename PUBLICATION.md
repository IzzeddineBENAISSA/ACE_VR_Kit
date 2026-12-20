# Verify ACE VR Pulse 4.3.13

**Windows x64** · `ACE-VR-Pulse-4.3.13-win-x64.zip` · 43,542,901 bytes

ZIP SHA-256: `71ebdaa5ebfa4926186291836f9997f196a15a6af3d9b559096109d490b7271f`

RSA public key fingerprint (SHA-256 of DER SubjectPublicKeyInfo): `5139637f6e8b416abb0c66cfba0e56650953d15dfc29e3874ce8556f52467296`

## Before running Pulse

Download the Windows ZIP, **SHA256SUMS.txt** and **SHA256SUMS.txt.sig** from the [official release](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v4.3.13) into one folder. Get [Verify-Pulse.ps1](Verify-Pulse.ps1) from this repository, not from an unverified archive. It contains the public key and makes no network requests. Run it from that folder:

```powershell
.\Verify-Pulse.ps1 -Folder .
```

If scripts are restricted, do not disable Windows protections. To check the ZIP alone, compare this result with the SHA-256 above:

```powershell
Get-FileHash -LiteralPath .\ACE-VR-Pulse-4.3.13-win-x64.zip -Algorithm SHA256
```

Alternatively, use OpenSSL with the [public key](Pulse-public.pem):

```text
openssl dgst -sha256 -verify Pulse-public.pem -signature SHA256SUMS.txt.sig SHA256SUMS.txt
```

Then compare the ZIP digest with the signed list. This is a detached signature, not Authenticode. Windows may show an unknown publisher. Do not bypass security warnings.

## Scope and privacy

Pulse checks packaged file sizes and hashes against an embedded manifest at startup. Verify the ZIP first: a modified launcher is not a trusted verifier. These checks cannot protect against simultaneous replacement of all trusted references.

The Windows package includes compiled code and embedded PowerShell orchestration, not the original Pulse development tree. It excludes player profiles, backups, logs, learning history, Steam IDs, private keys, game files and replacement NVIDIA DLLs. Cheeky's initial configuration omits machine-specific eye calibration. Local reports can contain paths; redact them before sharing.

[Third-party components](THIRD_PARTY_NOTICES.md) retain their licenses. No frame rate, compatibility or absolute tamper resistance is guaranteed. Extract updates into a new folder. [Previous version: 4.3.10](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v4.3.10).
