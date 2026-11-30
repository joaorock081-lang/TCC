Add-Type -AssemblyName System.Xml

# Test XML parsing of a sample slide with &amp;
$xmlDoc = New-Object System.Xml.XmlDocument
try {
    $xmlDoc.LoadXml('<p:sp xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"><a:p><a:r><a:t>Desenvolvedor & Autor</a:t></a:r></a:p></p:sp>')
    Write-Host "Raw & loaded without error (unexpected!)"
} catch {
    Write-Host "Caught expected XML Error with raw &: $($_.Exception.Message)"
}

try {
    $xmlDoc.LoadXml('<p:sp xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"><a:p><a:r><a:t>Desenvolvedor &amp; Autor</a:t></a:r></a:p></p:sp>')
    Write-Host "Success with &amp;!"
} catch {
    Write-Host "Error with &amp;: $($_.Exception.Message)"
}
