Add-Type -AssemblyName System.IO.Compression.FileSystem

$zip = [System.IO.Compression.ZipFile]::OpenRead("Black and Blue Modern Logistic Presentation.pptx")
$entry1 = $zip.GetEntry("ppt/presentation.xml")
$sr1 = New-Object System.IO.StreamReader($entry1.Open())
$xml1 = $sr1.ReadToEnd()
$sr1.Close()

$entry2 = $zip.GetEntry("ppt/_rels/presentation.xml.rels")
$sr2 = New-Object System.IO.StreamReader($entry2.Open())
$xml2 = $sr2.ReadToEnd()
$sr2.Close()
$zip.Dispose()

Write-Host "=== SLD ID LST ==="
[regex]::Match($xml1, '<p:sldIdLst>[\s\S]*?</p:sldIdLst>').Value
Write-Host "=== RELS FOR SLIDES ==="
[regex]::Matches($xml2, '<Relationship [^>]*Target="slides/slide[^"]*"[^>]*/>') | ForEach-Object { Write-Host $_.Value }
