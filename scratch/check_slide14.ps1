Add-Type -AssemblyName System.IO.Compression.FileSystem

$zip = [System.IO.Compression.ZipFile]::OpenRead("Black and Blue Modern Logistic Presentation.pptx")
$entry = $zip.GetEntry("ppt/slides/slide14.xml")
$sr = New-Object System.IO.StreamReader($entry.Open())
$xml = $sr.ReadToEnd()
$sr.Close()
$zip.Dispose()

$matches = [regex]::Matches($xml, '<p:sp>[\s\S]*?</p:sp>')
foreach ($m in $matches) {
    $sp = $m.Value
    $name = if ($sp -match 'name="([^"]+)"') { $Matches[1] } else { '?' }
    $off = if ($sp -match '<a:off x="(\d+)" y="(\d+)"/>') { "$($Matches[1]), $($Matches[2])" } else { '?' }
    $ext = if ($sp -match '<a:ext cx="(\d+)" cy="(\d+)"/>') { "$($Matches[1]), $($Matches[2])" } else { '?' }
    $t = ([regex]::Matches($sp, '<a:t>([^<]*)</a:t>') | ForEach-Object { $_.Groups[1].Value }) -join ' '
    $sz = if ($sp -match 'sz="(\d+)"') { $Matches[1] } else { '?' }
    Write-Host "[$name] off=($off) ext=($ext) sz=$sz : $t"
}
