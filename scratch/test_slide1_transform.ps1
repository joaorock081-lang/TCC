Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Xml
. "$PWD\scratch\modify_shape_helper.ps1"

$zip = [System.IO.Compression.ZipFile]::OpenRead("Black and Blue Modern Logistic Presentation.pptx")
$entry = $zip.GetEntry("ppt/slides/slide1.xml")
$sr = New-Object System.IO.StreamReader($entry.Open())
$xml = $sr.ReadToEnd()
$sr.Close()
$zip.Dispose()

# Apply modifications to Slide 1
$xml = Modify-Shape $xml "TextBox 15" @{
    text = "PORTAL DO VESTIBULANDO • TCC 2026"
    x = "8509167"
    y = "2500000"
    w = "8500000"
    h = "500000"
    sz = "2200"
    spcPts = "2800"
}

$xml = Modify-Shape $xml "TextBox 14" @{
    text = "EstudaMais"
    x = "8509167"
    y = "3100000"
    w = "8500000"
    h = "1100000"
    sz = "6000"
    spcPts = "6800"
}

$xml = Modify-Shape $xml "TextBox 16" @{
    text = "Plataforma Web inteligente desenvolvida para orientar o vestibulando de escola pública sobre exatamente o que, quando e como estudar para ser aprovado nos vestibulares."
    x = "8509167"
    y = "4400000"
    w = "8000000"
    h = "1800000"
    sz = "1500"
    spcPts = "2200"
}

# Check XML validity
$doc = New-Object System.Xml.XmlDocument
$doc.LoadXml($xml)
Write-Host "Slide 1 transformed successfully and XML is 100% valid!"
