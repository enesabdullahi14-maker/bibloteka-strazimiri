$ErrorActionPreference = "Stop"

$outPath = Join-Path $PSScriptRoot "Biblioteka-Strazimiri-Prezantim.pptx"
$work = Join-Path $PSScriptRoot "_pptx_build"

if (Test-Path $work) { Remove-Item -LiteralPath $work -Recurse -Force }
if (Test-Path $outPath) { Remove-Item -LiteralPath $outPath -Force }

New-Item -ItemType Directory -Force -Path $work, "$work\_rels", "$work\docProps", "$work\ppt", "$work\ppt\_rels", "$work\ppt\slides", "$work\ppt\slides\_rels", "$work\ppt\theme", "$work\ppt\slideLayouts", "$work\ppt\slideLayouts\_rels", "$work\ppt\slideMasters", "$work\ppt\slideMasters\_rels" | Out-Null

$colors = @{
  Ink = "15120F"
  Paper = "F4EFE6"
  Ivory = "FFFAF1"
  Wine = "7A1F33"
  Gold = "C79A3B"
  Teal = "176B6B"
  Moss = "62764C"
  Blue = "263F75"
  Line = "D8D0C2"
}

function X([string]$value) {
  return [System.Security.SecurityElement]::Escape($value)
}

function Emu([double]$pt) {
  return [int]($pt * 12700)
}

function TextXml($id, $text, $x, $y, $w, $h, $size, $color, $bold = $false, $font = "Aptos", $fill = $null, $line = $null) {
  $offX = Emu $x; $offY = Emu $y; $extW = Emu $w; $extH = Emu $h
  $sz = [int]($size * 100)
  $b = if ($bold) { ' b="1"' } else { "" }
  $fillXml = if ($fill) { "<p:spPr><a:xfrm><a:off x=`"$offX`" y=`"$offY`"/><a:ext cx=`"$extW`" cy=`"$extH`"/></a:xfrm><a:prstGeom prst=`"rect`"><a:avLst/></a:prstGeom><a:solidFill><a:srgbClr val=`"$fill`"/></a:solidFill></p:spPr>" } else { "<p:spPr><a:xfrm><a:off x=`"$offX`" y=`"$offY`"/><a:ext cx=`"$extW`" cy=`"$extH`"/></a:xfrm><a:prstGeom prst=`"rect`"><a:avLst/></a:prstGeom><a:noFill/><a:ln><a:noFill/></a:ln></p:spPr>" }
  $lines = (X $text) -split "&#xA;|`n|`r"
  $paras = foreach ($lineText in $lines) {
    "<a:p><a:r><a:rPr lang=`"sq-AL`" sz=`"$sz`"$b><a:solidFill><a:srgbClr val=`"$color`"/></a:solidFill><a:latin typeface=`"$font`"/></a:rPr><a:t>$lineText</a:t></a:r><a:endParaRPr lang=`"sq-AL`" sz=`"$sz`"/></a:p>"
  }
  return "<p:sp><p:nvSpPr><p:cNvPr id=`"$id`" name=`"Text $id`"/><p:cNvSpPr txBox=`"1`"/><p:nvPr/></p:nvSpPr>$fillXml<p:txBody><a:bodyPr wrap=`"square`" lIns=`"0`" tIns=`"0`" rIns=`"0`" bIns=`"0`"/><a:lstStyle/>$($paras -join '')</p:txBody></p:sp>"
}

function RectXml($id, $x, $y, $w, $h, $fill, $line = $null) {
  $offX = Emu $x; $offY = Emu $y; $extW = Emu $w; $extH = Emu $h
  $lineXml = if ($line) { "<a:ln><a:solidFill><a:srgbClr val=`"$line`"/></a:solidFill></a:ln>" } else { "<a:ln><a:noFill/></a:ln>" }
  return "<p:sp><p:nvSpPr><p:cNvPr id=`"$id`" name=`"Rectangle $id`"/><p:cNvSpPr/><p:nvPr/></p:nvSpPr><p:spPr><a:xfrm><a:off x=`"$offX`" y=`"$offY`"/><a:ext cx=`"$extW`" cy=`"$extH`"/></a:xfrm><a:prstGeom prst=`"rect`"><a:avLst/></a:prstGeom><a:solidFill><a:srgbClr val=`"$fill`"/></a:solidFill>$lineXml</p:spPr><p:txBody><a:bodyPr/><a:lstStyle/><a:p/></p:txBody></p:sp>"
}

function SlideXml($shapes) {
  return "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><p:sld xmlns:a=`"http://schemas.openxmlformats.org/drawingml/2006/main`" xmlns:r=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships`" xmlns:p=`"http://schemas.openxmlformats.org/presentationml/2006/main`"><p:cSld><p:spTree><p:nvGrpSpPr><p:cNvPr id=`"1`" name=`"`"/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr><a:xfrm><a:off x=`"0`" y=`"0`"/><a:ext cx=`"0`" cy=`"0`"/><a:chOff x=`"0`" y=`"0`"/><a:chExt cx=`"0`" cy=`"0`"/></a:xfrm></p:grpSpPr>$($shapes -join '')</p:spTree></p:cSld><p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr></p:sld>"
}

function HeaderShapes($title, $num) {
  return @(
    RectXml 2 0 0 960 540 $colors.Paper
    RectXml 3 0 0 960 58 $colors.Ink
  TextXml 4 "Biblioteka Strazimiri" 34 17 260 26 14 $colors.Ivory $true
    TextXml 5 $num 882 17 50 26 13 $colors.Gold $true
    TextXml 6 $title 68 86 760 58 30 $colors.Ink $true "Georgia"
  )
}

function BulletText($items) {
  return (($items | ForEach-Object { "- $_" }) -join "`n")
}

function CardShapes($id, $title, $body, $x, $y, $w, $h, $accent) {
  return @(
    RectXml ($id) $x $y $w $h $colors.Ivory $colors.Line
    RectXml ($id + 1) $x $y 8 $h $accent
    TextXml ($id + 2) $title ($x + 22) ($y + 18) ($w - 34) 26 17 $colors.Ink $true
    TextXml ($id + 3) $body ($x + 22) ($y + 52) ($w - 34) ($h - 60) 13 $colors.Ink
  )
}

$slides = New-Object System.Collections.Generic.List[string]

$slides.Add((SlideXml @(
  RectXml 2 0 0 960 540 $colors.Ink
  RectXml 3 598 0 362 540 $colors.Wine
  RectXml 4 650 76 230 340 $colors.Gold
  RectXml 5 682 108 166 276 $colors.Ink
  TextXml 6 "A" 710 132 120 110 78 $colors.Ivory $true "Georgia"
  TextXml 7 "Biblioteka Strazimiri" 70 120 560 90 52 $colors.Ivory $true "Georgia"
  TextXml 8 "Website kompleks, unik dhe interaktiv per nje biblioteke moderne: katalog, rezervime, evente, anetaresim dhe panel menaxhimi." 74 226 480 90 20 $colors.Paper
  TextXml 9 "Projekt website profesional per biblioteke moderne" 74 430 520 24 15 $colors.Gold $true
)))

$slides.Add((SlideXml @(
  HeaderShapes "Qellimi i projektit" "02"
  TextXml 10 (BulletText @("Te prezantoje nje biblioteke si qender moderne kulture dhe teknologjie.","Te lejoje vizitorin te kerkoje libra, te beje rezervime dhe te ndjeke evente.","Te ofroje nje panel menaxhimi per aktivitetet dhe statistikat kryesore.","Te duket profesional ne kompjuter, tablet dhe telefon.")) 86 172 760 180 21 $colors.Ink
  RectXml 20 84 390 190 100 $colors.Wine
  TextXml 21 "8" 102 406 150 38 28 $colors.Ivory $true
  TextXml 22 "tituj ne katalog" 102 448 150 24 13 $colors.Ivory
  RectXml 23 294 390 190 100 $colors.Teal
  TextXml 24 "7" 312 406 150 38 28 $colors.Ivory $true
  TextXml 25 "seksione kryesore" 312 448 150 24 13 $colors.Ivory
  RectXml 26 504 390 190 100 $colors.Blue
  TextXml 27 "100%" 522 406 150 38 28 $colors.Ivory $true
  TextXml 28 "gjendje lokale" 522 448 150 24 13 $colors.Ivory
  RectXml 29 714 390 190 100 $colors.Moss
  TextXml 30 "0" 732 406 150 38 28 $colors.Ivory $true
  TextXml 31 "pa instalim" 732 448 150 24 13 $colors.Ivory
)))

$slides.Add((SlideXml @(
  HeaderShapes "Problemi qe zgjidh" "03"
  CardShapes 10 "Bibliotekat shpesh duken statike" "Faqet e thjeshta japin vetem orarin dhe adresen, por nuk ndihmojne perdoruesin te veproje." 70 170 245 190 $colors.Wine
  CardShapes 20 "Perdoruesi kerkon shpejtesi" "Nxenesit dhe lexuesit duan te filtrojne libra, te rezervojne dhe te shohin evente pa humbur kohe." 358 170 245 190 $colors.Teal
  CardShapes 30 "Menaxhimi kerkon pasqyre" "Stafi ka nevoje per statistika, aktivitet te fundit dhe gjendje te kapacitetit." 646 170 245 190 $colors.Blue
  TextXml 44 "Zgjidhja: nje portal i vetem qe bashkon prezantimin, sherbimin dhe menaxhimin." 96 414 780 40 20 $colors.Ink $true
)))

$slides.Add((SlideXml @(
  HeaderShapes "Struktura e website-it" "04"
  CardShapes 10 "Hero profesional" "Identitet vizual, thirrje per veprim dhe statistika te shpejta." 56 160 250 130 $colors.Gold
  CardShapes 20 "Katalog interaktiv" "Kerko, filtro, rendit, rezervo libra dhe shto ne favorite." 356 160 250 130 $colors.Wine
  CardShapes 30 "Reader dixhital" "Fragment leximi me kontroll fonti, kontrasti dhe shenime." 656 160 250 130 $colors.Teal
  CardShapes 40 "Evente + rezervime" "Kalendari kulturor, pjesemarrje dhe rezervim ambientesh studimi." 206 330 250 130 $colors.Blue
  CardShapes 50 "Dashboard" "Statistika, activity feed dhe harte simbolike e zonave." 506 330 250 130 $colors.Moss
)))

$slides.Add((SlideXml @(
  HeaderShapes "Funksionalitetet kryesore" "05"
  TextXml 10 (BulletText @("Katalog librash me titull, autor, zhaner, vit, status, gjuhe, tag dhe vleresim.","Filtra sipas zhanrit, statusit dhe renditje sipas vleresimit, vitit ose alfabetit.","Rezervime librash dhe lista e favoriteve, te ruajtura ne browser.","Sugjerim inteligjent bazuar ne librin e zgjedhur.","Forma per rezervim salle, newsletter, anetaresim dhe propozim eventi.","Dashboard me metrika dhe aktivitetet e fundit.")) 76 164 820 250 19 $colors.Ink
)))

$slides.Add((SlideXml @(
  HeaderShapes "Pervoja e perdoruesit" "06"
  RectXml 10 94 160 148 100 $colors.Wine
  TextXml 11 "1" 152 184 40 36 28 $colors.Ivory $true
  TextXml 12 "Hap website-in" 82 278 180 30 16 $colors.Ink $true
  RectXml 13 302 160 148 100 $colors.Teal
  TextXml 14 "2" 360 184 40 36 28 $colors.Ivory $true
  TextXml 15 "Kerko librin" 292 278 180 30 16 $colors.Ink $true
  RectXml 16 510 160 148 100 $colors.Blue
  TextXml 17 "3" 568 184 40 36 28 $colors.Ivory $true
  TextXml 18 "Rezervo / ruaj" 494 278 190 30 16 $colors.Ink $true
  RectXml 19 718 160 148 100 $colors.Moss
  TextXml 20 "4" 776 184 40 36 28 $colors.Ivory $true
  TextXml 21 "Shiko dashboard" 702 278 190 30 16 $colors.Ink $true
  TextXml 22 "Website-i eshte ndertuar qe vizitori te mos lexoje vetem informacion, por te kryeje veprime reale si ne nje sistem funksional." 105 370 760 70 20 $colors.Ink
)))

$slides.Add((SlideXml @(
  HeaderShapes "Dizajni vizual" "07"
  TextXml 10 (BulletText @("Identitet elegant me ngjyra te erreta, bordo, ari, teal dhe ton letre.","Hero me imazh biblioteke dhe tipografi te madhe per impakt ne prezantim.","Karta te qarta per libra, sherbime dhe evente.","Layout responsiv qe pershtatet ne ekran te vogel dhe te madh.","Ndjesi premium: jo vetem faqe shkolle, por produkt i plote web.")) 78 168 520 210 19 $colors.Ink
  RectXml 20 650 152 64 64 $colors.Ink
  RectXml 21 728 152 64 64 $colors.Wine
  RectXml 22 806 152 64 64 $colors.Gold
  RectXml 23 650 234 64 64 $colors.Teal
  RectXml 24 728 234 64 64 $colors.Moss
  RectXml 25 806 234 64 64 $colors.Blue
  TextXml 26 "Paleta e projektit" 650 330 240 30 18 $colors.Ink $true
  TextXml 27 "Ngjyrat jane zgjedhur per te dhene ndjesi kulture, serioziteti dhe teknologjie." 650 364 238 80 14 $colors.Ink
)))

$slides.Add((SlideXml @(
  HeaderShapes "Teknologjite e perdorura" "08"
  CardShapes 10 "HTML" "Struktura e faqes: header, hero, katalog, evente, booking, dashboard, modal dhe forma." 70 170 250 190 $colors.Wine
  CardShapes 20 "CSS" "Dizajni responsiv, ngjyrat, grid layout, karta, modal, toolbar, tipografi dhe efekte hover." 355 170 250 190 $colors.Teal
  CardShapes 30 "JavaScript" "Filtrim katalogu, ruajtje ne localStorage, rezervime, evente, dashboard dhe veprime dinamike." 640 170 250 190 $colors.Blue
  TextXml 44 "Avantazh: projekti punon direkt nga browser-i dhe mund te hostohet ne GitHub Pages pa backend." 94 410 780 34 19 $colors.Ink $true
)))

$slides.Add((SlideXml @(
  HeaderShapes "Te dhenat dhe logjika" "09"
  TextXml 10 (BulletText @("Librat dhe eventet jane te ruajtura si objekte JavaScript.","Funksioni filteredBooks() ben kerkimin, filtrimin dhe renditjen.","localStorage ruan rezervimet, favoritet, eventet e reja dhe shenimet e leximit.","renderAll() rifreskon katalogun, rezervimet, eventet dhe dashboard-in.","Formularet simulojne veprime reale dhe shtojne aktivitete ne panel.")) 80 166 810 210 19 $colors.Ink
  RectXml 20 118 400 724 54 $colors.Ink
  TextXml 21 "Data -> Filter -> Render -> Save -> Dashboard" 168 414 650 26 21 $colors.Gold $true
)))

$slides.Add((SlideXml @(
  HeaderShapes "Si prezantohet live" "10"
  TextXml 10 (BulletText @("Hap index.html ose linkun e GitHub Pages.","Trego hero section dhe shpjego idene e bibliotekes moderne.","Shko te katalogu: kerko nje liber, filtro zhanrin dhe bej rezervim.","Shto nje liber ne favorite dhe trego panelin e rezervimeve.","Hap reader-in, ndrysho fontin/kontrastin dhe shkruaj nje shenim.","Propozo nje event ose rezervo nje salle studimi.","Mbylle me dashboard-in dhe statistikat.")) 80 152 820 286 18 $colors.Ink
)))

$slides.Add((SlideXml @(
  HeaderShapes "Pikat qe e bejne unik" "11"
  CardShapes 10 "Nuk eshte vetem dizajn" "Ka veprime reale, te dhena dinamike dhe ruajtje lokale." 70 160 250 190 $colors.Wine
  CardShapes 20 "Nuk eshte vetem katalog" "Bashkon lexim, evente, anetaresim, booking dhe dashboard." 355 160 250 190 $colors.Teal
  CardShapes 30 "Gati per internet" "Mund te publikohet ne GitHub Pages me tre skedare statike." 640 160 250 190 $colors.Blue
  TextXml 44 "Ky projekt tregon aftesi ne UI/UX, organizim te kodit, logjike interaktive dhe prezantim profesional." 100 414 760 46 20 $colors.Ink $true
)))

$slides.Add((SlideXml @(
  HeaderShapes "Permiresime te ardhshme" "12"
  TextXml 10 (BulletText @("Login per lexuesit dhe stafin.","Backend real me databaze per libra, perdorues dhe rezervime.","QR code per cdo liber dhe skanim ne hyrje/dalje.","Sistem njoftimesh me email per kthimin e librave.","Panel administratori per te shtuar libra pa ndryshuar kodin.","Statistika me grafike dhe eksport raportesh.")) 82 164 800 250 20 $colors.Ink
)))

$slides.Add((SlideXml @(
  RectXml 2 0 0 960 540 $colors.Ink
  RectXml 3 0 428 960 112 $colors.Wine
  TextXml 4 "Faleminderit" 84 138 700 86 58 $colors.Ivory $true "Georgia"
  TextXml 5 "Biblioteka Strazimiri tregon si nje ide klasike, biblioteka, mund te kthehet ne nje platforme dixhitale moderne dhe elegante." 90 246 740 72 22 $colors.Paper
  TextXml 6 "Demo: index.html ose GitHub Pages" 90 462 520 28 18 $colors.Gold $true
)))

$contentTypes = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>
  <Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>
  <Override PartName="/ppt/presentation.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml"/>
  <Override PartName="/ppt/slideMasters/slideMaster1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideMaster+xml"/>
  <Override PartName="/ppt/slideLayouts/slideLayout1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideLayout+xml"/>
  <Override PartName="/ppt/theme/theme1.xml" ContentType="application/vnd.openxmlformats-officedocument.theme+xml"/>
$(
  for ($i = 1; $i -le $slides.Count; $i++) {
    "  <Override PartName=`"/ppt/slides/slide$i.xml`" ContentType=`"application/vnd.openxmlformats-officedocument.presentationml.slide+xml`"/>"
  }
)
</Types>
"@

$rootRels = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="ppt/presentation.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>
</Relationships>
"@

$slideIds = for ($i = 1; $i -le $slides.Count; $i++) { "<p:sldId id=`"$([int](255 + $i))`" r:id=`"rId$i`"/>" }
$presentationXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:presentation xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
  <p:sldMasterIdLst><p:sldMasterId id="2147483648" r:id="rId$($slides.Count + 1)"/></p:sldMasterIdLst>
  <p:sldIdLst>$($slideIds -join '')</p:sldIdLst>
  <p:sldSz cx="12192000" cy="6858000" type="wide"/>
  <p:notesSz cx="6858000" cy="9144000"/>
  <p:defaultTextStyle/>
</p:presentation>
"@

$presentationRels = "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><Relationships xmlns=`"http://schemas.openxmlformats.org/package/2006/relationships`">"
for ($i = 1; $i -le $slides.Count; $i++) {
  $presentationRels += "<Relationship Id=`"rId$i`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/slide`" Target=`"slides/slide$i.xml`"/>"
}
$presentationRels += "<Relationship Id=`"rId$($slides.Count + 1)`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster`" Target=`"slideMasters/slideMaster1.xml`"/></Relationships>"

$coreXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" xmlns:dcmitype="http://purl.org/dc/dcmitype/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <dc:title>Biblioteka Strazimiri - Prezantim</dc:title>
  <dc:creator>Codex</dc:creator>
  <cp:lastModifiedBy>Codex</cp:lastModifiedBy>
  <dcterms:created xsi:type="dcterms:W3CDTF">2026-06-01T00:00:00Z</dcterms:created>
  <dcterms:modified xsi:type="dcterms:W3CDTF">2026-06-01T00:00:00Z</dcterms:modified>
</cp:coreProperties>
"@

$appXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties" xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes">
  <Application>Microsoft PowerPoint</Application>
  <PresentationFormat>On-screen Show (16:9)</PresentationFormat>
  <Slides>$($slides.Count)</Slides>
  <Company>Biblioteka Strazimiri</Company>
</Properties>
"@

$layoutXml = "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><p:sldLayout xmlns:a=`"http://schemas.openxmlformats.org/drawingml/2006/main`" xmlns:r=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships`" xmlns:p=`"http://schemas.openxmlformats.org/presentationml/2006/main`" type=`"blank`" preserve=`"1`"><p:cSld name=`"Blank`"><p:spTree><p:nvGrpSpPr><p:cNvPr id=`"1`" name=`"`"/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr><a:xfrm><a:off x=`"0`" y=`"0`"/><a:ext cx=`"0`" cy=`"0`"/><a:chOff x=`"0`" y=`"0`"/><a:chExt cx=`"0`" cy=`"0`"/></a:xfrm></p:grpSpPr></p:spTree></p:cSld><p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr></p:sldLayout>"
$masterXml = "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><p:sldMaster xmlns:a=`"http://schemas.openxmlformats.org/drawingml/2006/main`" xmlns:r=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships`" xmlns:p=`"http://schemas.openxmlformats.org/presentationml/2006/main`"><p:cSld><p:spTree><p:nvGrpSpPr><p:cNvPr id=`"1`" name=`"`"/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr><a:xfrm><a:off x=`"0`" y=`"0`"/><a:ext cx=`"0`" cy=`"0`"/><a:chOff x=`"0`" y=`"0`"/><a:chExt cx=`"0`" cy=`"0`"/></a:xfrm></p:grpSpPr></p:spTree></p:cSld><p:clrMap bg1=`"lt1`" tx1=`"dk1`" bg2=`"lt2`" tx2=`"dk2`" accent1=`"accent1`" accent2=`"accent2`" accent3=`"accent3`" accent4=`"accent4`" accent5=`"accent5`" accent6=`"accent6`" hlink=`"hlink`" folHlink=`"folHlink`"/><p:sldLayoutIdLst><p:sldLayoutId id=`"2147483649`" r:id=`"rId1`"/></p:sldLayoutIdLst><p:txStyles><p:titleStyle/><p:bodyStyle/><p:otherStyle/></p:txStyles></p:sldMaster>"
$themeXml = "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><a:theme xmlns:a=`"http://schemas.openxmlformats.org/drawingml/2006/main`" name=`"Strazimiri`"><a:themeElements><a:clrScheme name=`"Strazimiri`"><a:dk1><a:srgbClr val=`"$($colors.Ink)`"/></a:dk1><a:lt1><a:srgbClr val=`"$($colors.Ivory)`"/></a:lt1><a:dk2><a:srgbClr val=`"$($colors.Wine)`"/></a:dk2><a:lt2><a:srgbClr val=`"$($colors.Paper)`"/></a:lt2><a:accent1><a:srgbClr val=`"$($colors.Wine)`"/></a:accent1><a:accent2><a:srgbClr val=`"$($colors.Gold)`"/></a:accent2><a:accent3><a:srgbClr val=`"$($colors.Teal)`"/></a:accent3><a:accent4><a:srgbClr val=`"$($colors.Blue)`"/></a:accent4><a:accent5><a:srgbClr val=`"$($colors.Moss)`"/></a:accent5><a:accent6><a:srgbClr val=`"888888`"/></a:accent6><a:hlink><a:srgbClr val=`"0000FF`"/></a:hlink><a:folHlink><a:srgbClr val=`"800080`"/></a:folHlink></a:clrScheme><a:fontScheme name=`"Aptos`"><a:majorFont><a:latin typeface=`"Aptos Display`"/></a:majorFont><a:minorFont><a:latin typeface=`"Aptos`"/></a:minorFont></a:fontScheme><a:fmtScheme name=`"Strazimiri`"><a:fillStyleLst><a:solidFill><a:schemeClr val=`"phClr`"/></a:solidFill></a:fillStyleLst><a:lnStyleLst><a:ln w=`"6350`"><a:solidFill><a:schemeClr val=`"phClr`"/></a:solidFill></a:ln></a:lnStyleLst><a:effectStyleLst><a:effectStyle><a:effectLst/></a:effectStyle></a:effectStyleLst><a:bgFillStyleLst><a:solidFill><a:schemeClr val=`"phClr`"/></a:solidFill></a:bgFillStyleLst></a:fmtScheme></a:themeElements></a:theme>"

Set-Content -LiteralPath "$work\[Content_Types].xml" -Value $contentTypes -Encoding UTF8
Set-Content -LiteralPath "$work\_rels\.rels" -Value $rootRels -Encoding UTF8
Set-Content -LiteralPath "$work\docProps\core.xml" -Value $coreXml -Encoding UTF8
Set-Content -LiteralPath "$work\docProps\app.xml" -Value $appXml -Encoding UTF8
Set-Content -LiteralPath "$work\ppt\presentation.xml" -Value $presentationXml -Encoding UTF8
Set-Content -LiteralPath "$work\ppt\_rels\presentation.xml.rels" -Value $presentationRels -Encoding UTF8
Set-Content -LiteralPath "$work\ppt\slideLayouts\slideLayout1.xml" -Value $layoutXml -Encoding UTF8
Set-Content -LiteralPath "$work\ppt\slideLayouts\_rels\slideLayout1.xml.rels" -Value "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><Relationships xmlns=`"http://schemas.openxmlformats.org/package/2006/relationships`"/>" -Encoding UTF8
Set-Content -LiteralPath "$work\ppt\slideMasters\slideMaster1.xml" -Value $masterXml -Encoding UTF8
Set-Content -LiteralPath "$work\ppt\slideMasters\_rels\slideMaster1.xml.rels" -Value "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><Relationships xmlns=`"http://schemas.openxmlformats.org/package/2006/relationships`"><Relationship Id=`"rId1`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout`" Target=`"../slideLayouts/slideLayout1.xml`"/><Relationship Id=`"rId2`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme`" Target=`"../theme/theme1.xml`"/></Relationships>" -Encoding UTF8
Set-Content -LiteralPath "$work\ppt\theme\theme1.xml" -Value $themeXml -Encoding UTF8

for ($i = 1; $i -le $slides.Count; $i++) {
  Set-Content -LiteralPath "$work\ppt\slides\slide$i.xml" -Value $slides[$i - 1] -Encoding UTF8
  Set-Content -LiteralPath "$work\ppt\slides\_rels\slide$i.xml.rels" -Value "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><Relationships xmlns=`"http://schemas.openxmlformats.org/package/2006/relationships`"><Relationship Id=`"rId1`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout`" Target=`"../slideLayouts/slideLayout1.xml`"/></Relationships>" -Encoding UTF8
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory($work, $outPath)
Remove-Item -LiteralPath $work -Recurse -Force

Write-Host "Created: $outPath"
