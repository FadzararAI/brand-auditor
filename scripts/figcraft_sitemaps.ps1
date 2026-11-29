# Place IA sitemaps on existing Wireframes page only (page id 1). No new pages.
$ErrorActionPreference = 'Stop'
$path = 'C:\Users\fadza\OneDrive\Dokumen\Projects\brand-auditor\docs\ia\brand-auditor-wireframes.figcraft'

function Send-Fig($obj) {
  $client = New-Object System.Net.Sockets.TcpClient('127.0.0.1', 7979)
  $stream = $client.GetStream(); $stream.ReadTimeout = 300000
  $json = ($obj | ConvertTo-Json -Compress -Depth 80) + "`n"
  $b = [Text.Encoding]::UTF8.GetBytes($json); $stream.Write($b, 0, $b.Length)
  $buf = New-Object byte[] 8388608; $ms = New-Object IO.MemoryStream
  while ($true) {
    $n = $stream.Read($buf, 0, $buf.Length); if ($n -le 0) { break }
    $ms.Write($buf, 0, $n)
    if ([Text.Encoding]::UTF8.GetString($ms.ToArray()).Contains("`n")) { break }
  }
  $client.Close()
  return [Text.Encoding]::UTF8.GetString($ms.ToArray()).Trim()
}

function Exec($command, $params, $id = 1) {
  Send-Fig @{ id = $id; method = 'engine.execute'; timeoutMs = 300000; params = @{ command = $command; params = $params } }
}

function Batch($label, $commands) {
  Exec 'command.batch' @{ label = $label; commands = $commands } 20
}

Write-Host (Exec 'file.open' @{ path = $path } 1)
Write-Host (Exec 'page.select' @{ id = 1 } 2)

$ink = '#2B2B2B'
$mid = '#8A8A8A'
$line = '#C4C4C4'
$fill = '#EBEBEB'
$paper = '#FFFFFF'
$page = 1

function Frame($as, $name, $x, $y) {
  @{
    command = 'node.create'; as = $as
    params = @{
      type = 'frame'; name = $name; parent = $page
      props = @{
        x = $x; y = $y; width = 1280; height = 900
        layout = 'vertical'; gap = 16; padding = @(40, 40, 40, 40)
        fill = $paper; stroke = $line; strokeWeight = 1; clip = $true
      }
    }
  }
}

function Txt($as, $parent, $text, $size, $color, $style) {
  @{
    command = 'node.create'; as = $as
    params = @{
      type = 'text'; parent = @{ '$ref' = $parent }; text = $text
      props = @{ fontSize = $size; fontStyle = $style; fill = $color; fontFamily = 'Inter' }
    }
  }
}

function Box($as, $parent, $name, $props) {
  $p = @{ type = 'frame'; name = $name; parent = @{ '$ref' = $parent }; props = $props }
  @{ command = 'node.create'; as = $as; params = $p }
}

$c = @()

# --- Home sitemap ---
$c += (Frame 'smH' 'Sitemap · Home' 0 1000)
$c += (Txt 'smH_t' 'smH' 'SITEMAP — Home  (/)' 22 $ink 'SemiBold')
$c += (Txt 'smH_ux' 'smH' 'UX: Jakob · Hick · NN/g homepage. CTA: Browse Our Products' 12 $mid 'Regular')
$c += (Txt 'smH_body' 'smH' @"
Nav: Logo | Our Products | About Us | Contact | Cart

Hero
  Headline: See your brand on social, clearly.
  CTA → Our Products

What is a Brand Audit?
Who it is for (UMKM / SME)
What’s included (Performance assessment, audience feedback, and growth recommendations)
How it works (teaser)
Featured products → Our Products
Footer → About · Contact
"@ 14 $ink 'Regular')

# --- About ---
$c += (Frame 'smA' 'Sitemap · About Us' 1400 1000)
$c += (Txt 'smA_t' 'smA' 'SITEMAP — About Us  (/about)' 22 $ink 'SemiBold')
$c += (Txt 'smA_ux' 'smA' 'UX: Chunking · company info grouped (NN/g About)' 12 $mid 'Regular')
$c += (Txt 'smA_body' 'smA' @"
Nav (same)

Intro / About blurb
What is a Brand Audit?
What is it for? (UMKM / SME)
Services we provide
How it works (1–5)
CTA → Our Products
Footer
"@ 14 $ink 'Regular')

# --- Contact ---
$c += (Frame 'smC' 'Sitemap · Contact' 2800 1000)
$c += (Txt 'smC_t' 'smC' 'SITEMAP — Contact  (/contact)' 22 $ink 'SemiBold')
$c += (Txt 'smC_ux' 'smC' 'UX: Fitts (large submit) · single column form' 12 $mid 'Regular')
$c += (Txt 'smC_body' 'smC' @"
Nav (same)

Intro
Form
  Name (optional)
  Email (required)
  Order id (optional)
  Message (required)
  [ Send message ]
Email alternate
Footer
"@ 14 $ink 'Regular')

# --- Our Products ---
$c += (Frame 'smP' 'Sitemap · Our Products' 4200 1000)
$c += (Txt 'smP_t' 'smP' 'SITEMAP — Our Products  (/products)' 22 $ink 'SemiBold')
$c += (Txt 'smP_ux' 'smP' 'UX: Listing page · Hick (6 SKUs) · Similarity (same cards)' 12 $mid 'Regular')
$c += (Txt 'smP_body' 'smP' @"
Nav (same)

Header + intro
Product grid (identical cards)
  YouTube → /products/youtube
  TikTok → /products/tiktok
  Threads → /products/threads
  X → /products/x
  Facebook → /products/facebook
  Instagram → /products/instagram
  Each: name · blurb · price · [Add to cart] · [Details]

Shared “every audit includes”
Footer
"@ 14 $ink 'Regular')

# --- IA overview on Wireframes ---
$c += (Frame 'smO' 'Sitemap · Site overview' 0 2000)
$c += (Txt 'smO_t' 'smO' 'SITE OVERVIEW — marketing IA' 22 $ink 'SemiBold')
$c += (Txt 'smO_body' 'smO' @"
Home ──► Our Products ──► Product detail ──► Cart ──► Checkout …
  │
  ├── About Us
  └── Contact

Primary nav: Home · Our Products · About Us · Contact · Cart
Brand Writer copy: docs/brand/COPY.md
UX notes: docs/ia/UX_RESEARCH.md
"@ 14 $ink 'Regular')

Write-Host "Commands: $($c.Count)"
$r = Batch 'Wireframes page sitemaps' $c
if ($r -match '"ok":true') { Write-Host 'BATCH_OK' } else { Write-Host $r; exit 1 }
Write-Host (Exec 'file.save' @{ path = $path } 30)
