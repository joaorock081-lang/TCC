Add-Type -AssemblyName System.IO.Compression.FileSystem

$zip = [System.IO.Compression.ZipFile]::OpenRead("Black and Blue Modern Logistic Presentation.pptx")
$slides = @(1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 14)

foreach ($s in $slides) {
    $entry = $zip.GetEntry("ppt/slides/slide$s.xml")
    $sr = New-Object System.IO.StreamReader($entry.Open())
    $xml = $sr.ReadToEnd()
    $sr.Close()

    Write-Host "=================== SLIDE $s ==================="
    $matches = [regex]::Matches($xml, '<p:sp>[\s\S]*?</p:sp>')
    foreach ($m in $matches) {
        $sp = $m.Value
        if ($sp -match 'name="(TextBox\s+\d+)"') {
            $name = $Matches[1]
            $t = ([regex]::Matches($sp, '<a:t>([^<]*)</a:t>') | ForEach-Object { $_.Groups[1].Value }) -join ' '
            if ($t -notmatch 'Home|About|Content|Others|Page|Thynk|Unlimited|^\s*$') {
                $off = if ($sp -match '<a:off x="(\d+)" y="(\d+)"/>') { "x=$($Matches[1]), y=$($Matches[2])" } else { '?' }
                $ext = if ($sp -match '<a:ext cx="(\d+)" cy="(\d+)"/>') { "w=$($Matches[1]), h=$($Matches[2])" } else { '?' }
                $sz = if ($sp -match 'sz="(\d+)"') { $Matches[1] } else { '?' }
                Write-Host "  $name | $off | $ext | sz=$sz | Text: $t"
            }
        }
    }
}
$zip.Dispose()
