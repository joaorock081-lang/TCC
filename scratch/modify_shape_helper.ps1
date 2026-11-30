# Helper function to modify a shape in XML
function Modify-Shape($xml, $shapeName, $props) {
    # Match the shape by name
    $pattern = '(?s)<p:sp>[\s\S]*?<p:cNvPr[^>]*name="' + [regex]::Escape($shapeName) + '"[\s\S]*?</p:sp>'
    $m = [regex]::Match($xml, $pattern)
    if (-not $m.Success) {
        return $xml
    }
    $sp = $m.Value

    # 1. Update text if specified
    if ($props.ContainsKey("text")) {
        $newText = $props["text"].Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;")
        # Replace the first <a:t>...</a:t>
        if ($sp -match '<a:t>[\s\S]*?</a:t>') {
            $sp = [regex]::Replace($sp, '<a:t>[\s\S]*?</a:t>', "<a:t>$newText</a:t>", 1)
        }
    }

    # 2. Update font size (sz)
    if ($props.ContainsKey("sz")) {
        $newSz = $props["sz"]
        $sp = [regex]::Replace($sp, 'sz="\d+"', "sz=""$newSz""")
    }

    # 3. Update line spacing (spcPts)
    if ($props.ContainsKey("spcPts")) {
        $newSpc = $props["spcPts"]
        if ($sp -match '<a:spcPts val="\d+"/>') {
            $sp = [regex]::Replace($sp, '<a:spcPts val="\d+"/>', "<a:spcPts val=""$newSpc""/>")
        }
    }

    # 4. Update coordinates (off: x, y)
    if ($props.ContainsKey("x") -or $props.ContainsKey("y")) {
        $offMatch = [regex]::Match($sp, '<a:off x="(\d+)" y="(\d+)"/>')
        if ($offMatch.Success) {
            $curX = $offMatch.Groups[1].Value
            $curY = $offMatch.Groups[2].Value
            $newX = if ($props.ContainsKey("x")) { $props["x"] } else { $curX }
            $newY = if ($props.ContainsKey("y")) { $props["y"] } else { $curY }
            $sp = $sp.Replace($offMatch.Value, "<a:off x=""$newX"" y=""$newY""/>")
        }
    }

    # 5. Update dimensions (ext: w, h)
    if ($props.ContainsKey("w") -or $props.ContainsKey("h")) {
        $extMatch = [regex]::Match($sp, '<a:ext cx="(\d+)" cy="(\d+)"/>')
        if ($extMatch.Success) {
            $curW = $extMatch.Groups[1].Value
            $curH = $extMatch.Groups[2].Value
            $newW = if ($props.ContainsKey("w")) { $props["w"] } else { $curW }
            $newH = if ($props.ContainsKey("h")) { $props["h"] } else { $curH }
            $sp = $sp.Replace($extMatch.Value, "<a:ext cx=""$newW"" cy=""$newH""/>")
        }
    }

    # 6. Ensure Segoe UI / Arial fallback font
    $sp = [regex]::Replace($sp, 'typeface="Montserrat Bold"', 'typeface="Segoe UI Bold"')
    $sp = [regex]::Replace($sp, 'typeface="Montserrat"', 'typeface="Segoe UI"')

    return $xml.Replace($m.Value, $sp)
}
