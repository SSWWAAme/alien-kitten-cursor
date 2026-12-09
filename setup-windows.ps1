param([string]$Archive, [switch]$QuickOnly, [switch]$DownloadOnly)
$ErrorActionPreference = 'Stop'
function Hash-Archive([string]$File) {
    $s = [IO.File]::OpenRead($File)
    $alg = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($alg.ComputeHash($s)).Replace('-','').ToLowerInvariant() } finally { $s.Dispose(); $alg.Dispose() }
}
$name = 'alien-kitten-cursor-Windows.zip'
    $expected = '150fb6650e5ae1476ae909ab81c9665c7be2569a8039d2f8fccbe493ca10a84e'
    $parts = @(
        ,@('alien-kitten-cursor-Windows.zip.001','8752144dc36b07a96cc56db38b79ec0338e0fb02bc4578bd94855c6f99832280')
        ,@('alien-kitten-cursor-Windows.zip.002','5e6a125ed531d92a69ecd09db80a1c90a59c5e2c54f40aa8a0837e55c411d18b')
        ,@('alien-kitten-cursor-Windows.zip.003','a350dd90ee8c96f7cb21592191d269dcabf1728c7495ad7e82a9a07a10c21ebe')
        ,@('alien-kitten-cursor-Windows.zip.004','3e94b21c58d84e6bb33e412e779c53b85d8e342c35545ad6a7fb00befe5b9577')
        ,@('alien-kitten-cursor-Windows.zip.005','ad9dd00063a9294b97f6c09cac09622e79a47d3438071bae4c8e31b583efc3f4')
        ,@('alien-kitten-cursor-Windows.zip.006','ff209e6d7bbbdfb53bd0dc6317c62d35f8b38a60d1230542fe86bdab118d6640')
        ,@('alien-kitten-cursor-Windows.zip.007','3ef00265504c3759904fb3dfc3f3a948589fd53c54f98905d0a0a49a91ee604d')
        ,@('alien-kitten-cursor-Windows.zip.008','35de294d014595a6f51d1b9f59b32356cca8e5e78532c054671573df7e3773d8')
        ,@('alien-kitten-cursor-Windows.zip.009','f6d09667a1d80284dc573a9fc2ca318314a5548571f962f7d2de3038c3c73c6f')
        ,@('alien-kitten-cursor-Windows.zip.010','4e5d31d4c2e3803a340073472c99a8217a83fe45ad7a704e02343a453ffaa041')
        ,@('alien-kitten-cursor-Windows.zip.011','064771c86a29c2ed6bcb10471422bed16f01a61cf78e5e981e9380dd3262a475')
        ,@('alien-kitten-cursor-Windows.zip.012','8a217db893086ba06326d53c45e93feff440a721de9328f603133ea9e41b5ca0')
        ,@('alien-kitten-cursor-Windows.zip.013','1b1d6838a1fb1ed89b62bb41348fb741244849b9edba569065c7dc712071a688')
        ,@('alien-kitten-cursor-Windows.zip.014','3d16d8362a8125f8bae45c956e7310e0653c244490d0039af82e60fc596e8c87')
        ,@('alien-kitten-cursor-Windows.zip.015','cfdd52ce1bc76df09bfd7e7902ffbaf15d8cecf49a5593ca15a3be2b36c87e1f')
        ,@('alien-kitten-cursor-Windows.zip.016','e30f15f5f85ba38ee9fe687a47c4a31e4a12320d5e2c4dc25ac4290854213bd9')
        ,@('alien-kitten-cursor-Windows.zip.017','91b8fd64e23fc6c77f017874348612fc3a88bd9acbd89d95c11efedea0d4ca4f')
        ,@('alien-kitten-cursor-Windows.zip.018','47dce2175d63b66679c04ffe3a02d7f2d131096bb8545939280f76f0b0883e8f')
        ,@('alien-kitten-cursor-Windows.zip.019','03a9de4ae6d1447289cb862f05019ce519b5ad5008ec93c8e66f554ccaf4ace7')
    )
if ($QuickOnly) { throw '此主题的快速安装 ZIP 包含在 Windows 文件夹中' }
$cache = Join-Path $env:LOCALAPPDATA 'CursorThemes\Downloads\alien-kitten-cursor\v1.1.0'
[void][IO.Directory]::CreateDirectory($cache)
if (!$Archive) {
    $Archive = Join-Path $cache $name
    if (!(Test-Path -LiteralPath $Archive) -or (Hash-Archive $Archive) -ne $expected) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
        $pieces = @()
        foreach ($part in $parts) {
            $file = Join-Path $cache $part[0]
            if (!(Test-Path -LiteralPath $file) -or (Hash-Archive $file) -ne $part[1]) {
                $download = $file + '.' + [guid]::NewGuid().ToString('N')
                for ($attempt=0; $attempt -lt 4; $attempt++) {
                    try {
                        (New-Object Net.WebClient).DownloadFile(('https://github.com/SSWWAAme/alien-kitten-cursor/releases/download/v1.1.0/' + $part[0]), $download)
                        if ((Hash-Archive $download) -ne $part[1]) { throw '分段下载校验失败' }
                        Move-Item -LiteralPath $download -Destination $file -Force
                        break
                    } catch { if ($attempt -eq 3) { throw }; Start-Sleep -Seconds 2 }
                }
            }
            $pieces += $file
        }
        $joined = $Archive + '.' + [guid]::NewGuid().ToString('N')
        $target = [IO.File]::Open($joined,'CreateNew','Write','None')
        try {
            $buf=New-Object byte[] 1048576
            foreach ($file in $pieces) {
                $s=[IO.File]::OpenRead($file)
                try { while (($n=$s.Read($buf,0,$buf.Length)) -gt 0) { $target.Write($buf,0,$n) } } finally { $s.Dispose() }
            }
        } finally { $target.Dispose() }
        if ((Hash-Archive $joined) -ne $expected) { throw '合并后的 ZIP 未通过完整性检查' }
        Move-Item -LiteralPath $joined -Destination $Archive -Force
        foreach ($file in $pieces) { Remove-Item -LiteralPath $file -Force }
    }
}
if ((Hash-Archive $Archive) -ne $expected) { throw '完整包 SHA-256 校验失败' }
if ($QuickOnly -or $DownloadOnly) { Write-Output $Archive; return }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tmp)
try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($Archive,$tmp)
    & (Join-Path $tmp 'Windows（需要全部下载本文件夹）\install-windows.ps1')
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force
}
