# Windows PowerShell 5.1 / PowerShell 7. Offline, read-only verification.
param([string]$Folder=$PSScriptRoot)
$ErrorActionPreference='Stop'
$sum=Join-Path $Folder 'SHA256SUMS.txt'
$archive='ACE-VR-Pulse-4.3.17-win-x64.zip'
$key=[Security.Cryptography.RSAParameters]::new()
$key.Modulus=[Convert]::FromBase64String('7XgkI/2T3rRDPRTzmskxcjZ1HyWimp36HsvaT3uRqR6aCpd9cdqHbLVdIvG4Py63spxhPs6sdkH+fknM/0W9vgR/iqfjgkfxMdbZfkh+uCGK87+Zxo/332/fOkCFXmqnHwWofopaog1R/M79um2yr3yJ2qZTMKl9VNGmycA/tnKo2HuRaQTXNX7db+icA/IbyH4fpGP3OQ8DeQpARXsmhGMzEWqIao6Csmr0aBkbg2LZ8WckhM/l7qvddvmQbIfa0tPrj8U6arO0Kmfe9P2fWdYmdafkxt/XLO0TO3bTnPNfuRb1W5kVgp20irhuB2NUhont5k7TctiyrV8yUv5TEmwFGmH1ahSGQUOCCO0E1a2zK8ho59U8T06IA8in3wcGFtswWiyVn3G7ukbG8tufONQibr0n0i47U+gPWFjRTTD/Q5GTlOW7W99gSwzL7rBXWad1rIZBC7dvr/+EtDqydBlepus9mhAxxFmUYuB8fT42DeUPqxoB+DebsuMkPO7p')
$key.Exponent=[Convert]::FromBase64String('AQAB')
$rsa=[Security.Cryptography.RSACng]::new()
try {
    $rsa.ImportParameters($key)
    $bytes=[IO.File]::ReadAllBytes($sum)
    $sig=[IO.File]::ReadAllBytes("$sum.sig")
    if(!$rsa.VerifyData($bytes,$sig,[Security.Cryptography.HashAlgorithmName]::SHA256,[Security.Cryptography.RSASignaturePadding]::Pkcs1)){
        throw 'INVALID: checksum file signature'
    }
    $match=[regex]::Match([Text.Encoding]::ASCII.GetString($bytes),'(?m)^([a-fA-F0-9]{64})  '+[regex]::Escape($archive)+'$')
    if(!$match.Success -or (Get-FileHash -LiteralPath (Join-Path $Folder $archive) -Algorithm SHA256).Hash -ne $match.Groups[1].Value){
        throw 'INVALID: ZIP checksum'
    }
    Write-Output "OK: $archive / RSA-3072 signature and SHA-256 verified"
}finally{$rsa.Dispose()}
