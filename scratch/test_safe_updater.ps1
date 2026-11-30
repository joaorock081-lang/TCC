Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Xml

$zip = [System.IO.Compression.ZipFile]::OpenRead("Black and Blue Modern Logistic Presentation.pptx")
$entry = $zip.GetEntry("ppt/slides/slide1.xml")
$sr = New-Object System.IO.StreamReader($entry.Open())
$xml = $sr.ReadToEnd()
$sr.Close()
$zip.Dispose()

$shapePattern = '<p:sp>(?:(?!<p:sp>)[\s\S])*?</p:sp>'

$shapeUpdates = @{
    "TextBox 15" = @{
        text = "PORTAL DO VESTIBULANDO • TCC 2026"
        x = "8509167"; y = "2500000"; w = "8500000"; h = "500000"; sz = "2200"; spcPts = "2800"
    }
    "TextBox 14" = @{
        text = "EstudaMais"
        x = "8509167"; y = "3100000"; w = "8500000"; h = "1100000"; sz = "6000"; spcPts = "6800"
    }
    "TextBox 16" = @{
        text = "Plataforma Web inteligente desenvolvida para orientar o vestibulando de escola pública sobre exatamente o que, quando e como estudar para ser aprovado nos vestibulares."
        x = "8509167"; y = "4400000"; w = "8000000"; h = "1800000"; sz = "1500"; spcPts = "2200"
    }
}

$newXml = [regex]::Replace($xml, $shapePattern, {
    param($match)
    $sp = $match.Value
    $nameMatch = [regex]::Match($sp, '<p:cNvPr[^>]*name="([^"]+)"')
    if (-not $nameMatch.Success) { return $sp }
    $name = $nameMatch.Groups[1].Value

    if (-not $shapeUpdates.ContainsKey($name)) { return $sp }

    $props = $shapeUpdates[$name]
    if ($props.ContainsKey("text")) {
        $newText = $props["text"].Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;")
        $sp = [regex]::Replace($sp, '<a:t>[\s\S]*?</a:t>', "<a:t>$newText</a:t>", 1)
    }
    if ($props.ContainsKey("sz")) {
        $newSz = $props["sz"]
        $sp = [regex]::Replace($sp, 'sz="\d+"', "sz=""$newSz""")
    }
    if ($props.ContainsKey("spcPts")) {
        $newSpc = $props["spcPts"]
        if ($sp -match '<a:spcPts val="\d+"/>') {
            $sp = [regex]::Replace($sp, '<a:spcPts val="\d+"/>', "<a:spcPts val=""$newSpc""/>")
        }
    }
    if ($props.ContainsKey("x") -or $props.ContainsKey("y")) {
        $offMatch = [regex]::Match($sp, '<a:off x="(\d+)" y="(\d+)"/>')
        if ($offMatch.Success) {
            $newX = if ($props.ContainsKey("x")) { $props["x"] } else { $offMatch.Groups[1].Value }
            $newY = if ($props.ContainsKey("y")) { $props["y"] } else { $offMatch.Groups[2].Value }
            $sp = $sp.Replace($offMatch.Value, "<a:off x=""$newX"" y=""$newY""/>")
        }
    }
    if ($props.ContainsKey("w") -or $props.ContainsKey("h")) {
        $extMatch = [regex]::Match($sp, '<a:ext cx="(\d+)" cy="(\d+)"/>')
        if ($extMatch.Success) {
            $newW = if ($props.ContainsKey("w")) { $props["w"] } else { $extMatch.Groups[1].Value }
            $newH = if ($props.ContainsKey("h")) { $props["h"] } else { $extMatch.Groups[2].Value }
            $sp = $sp.Replace($extMatch.Value, "<a:ext cx=""$newW"" cy=""$newH""/>")
        }
    }
    return $sp
})

# Verify every shape in $newXml
$matches = [regex]::Matches($newXml, $shapePattern)
Write-Host "Total shapes found: $($matches.Count)"
foreach ($m in $matches) {
    $sp = $m.Value
    $name = if ($sp -match 'name="([^"]+)"') { $Matches[1] } else { '?' }
    $t = ([regex]::Matches($sp, '<a:t>([^<]*)</a:t>') | ForEach-Object { $_.Groups[1].Value }) -join ' '
    $off = if ($sp -match '<a:off x="(\d+)" y="(\d+)"/>') { "$($Matches[1]), $($Matches[2])" } else { '?' }
    $sz = if ($sp -match 'sz="(\d+)"') { $Matches[1] } else { '?' }
    if ($t.Trim() -ne '') {
        Write-Host "  [$name] off=($off) sz=$sz : $t"
    }
}
