# Real website PAGE wireframes on Wireframes page (id 1). Not sitemaps.
$ErrorActionPreference = 'Stop'
$path = 'C:\Users\fadza\OneDrive\Dokumen\Projects\brand-auditor\docs\ia\brand-auditor-wireframes.figcraft'

function Send-Fig($obj) {
  $client = New-Object System.Net.Sockets.TcpClient('127.0.0.1', 7979)
  $stream = $client.GetStream(); $stream.ReadTimeout = 300000
  $json = ($obj | ConvertTo-Json -Compress -Depth 100) + "`n"
  $b = [Text.Encoding]::UTF8.GetBytes($json); $stream.Write($b, 0, $b.Length)
  $buf = New-Object byte[] 16777216; $ms = New-Object IO.MemoryStream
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

function Batch($label, $commands, $id = 1) {
  Exec 'command.batch' @{ label = $label; commands = $commands } $id
}

Write-Host (Exec 'file.open' @{ path = $path } 1)
Write-Host (Exec 'page.select' @{ id = 1 } 2)

# Remove leftover sitemap boards + stray instance
Write-Host (Exec 'edit.delete' @{ ids = @(1032, 1036, 1040, 1044, 1047) } 3)

$ink = '#2B2B2B'
$mid = '#8A8A8A'
$line = '#C4C4C4'
$fill = '#EBEBEB'
$paper = '#FFFFFF'
$page = 1

# Kit component ids
$btnPrimary = 3
$btnSecondary = 5
$inputComp = 8
$cardComp = 29
$navComp = 40
$imageComp = 12

function PageFrame($as, $name, $x, $y, $h = 1400) {
  @{
    command = 'node.create'; as = $as
    params = @{
      type = 'frame'; name = $name; parent = $page
      props = @{
        x = $x; y = $y; width = 1280; height = $h
        layout = 'vertical'; gap = 0; padding = 0
        fill = $paper; stroke = $line; strokeWeight = 1; clip = $true
        sizingH = 'fixed'; sizingV = 'fixed'
      }
    }
  }
}

function Section($as, $parent, $name, $gap = 16) {
  @{
    command = 'node.create'; as = $as
    params = @{
      type = 'frame'; name = $name
      parent = @{ '$ref' = $parent }
      props = @{
        layout = 'vertical'; gap = $gap; padding = @(40, 48, 40, 48)
        width = 1280; sizingH = 'fixed'; sizingV = 'hug'
        fill = $paper
      }
    }
  }
}

function SoftSection($as, $parent, $name) {
  @{
    command = 'node.create'; as = $as
    params = @{
      type = 'frame'; name = $name
      parent = @{ '$ref' = $parent }
      props = @{
        layout = 'vertical'; gap = 16; padding = @(40, 48, 40, 48)
        width = 1280; sizingH = 'fixed'; sizingV = 'hug'
        fill = $fill
      }
    }
  }
}

function Txt($as, $parent, $text, $size, $color, $style) {
  @{
    command = 'node.create'; as = $as
    params = @{
      type = 'text'
      parent = @{ '$ref' = $parent }
      text = $text
      props = @{
        fontSize = $size; fontStyle = $style; fill = $color; fontFamily = 'Inter'
        sizingH = 'fill'
      }
    }
  }
}

function Row($as, $parent, $name, $gap = 12) {
  @{
    command = 'node.create'; as = $as
    params = @{
      type = 'frame'; name = $name
      parent = @{ '$ref' = $parent }
      props = @{
        layout = 'horizontal'; gap = $gap; crossAlign = 'center'
        sizingH = 'fill'; sizingV = 'hug'
      }
    }
  }
}

function Inst($as, $parent, $component, $name) {
  # $name kept for call-site clarity; instance.create only takes component/parent/x/y
  @{
    command = 'instance.create'; as = $as
    params = @{
      component = $component
      parent = @{ '$ref' = $parent }
    }
  }
}

$c = @()

# ========== HOME ==========
$c += (PageFrame 'home' 'Desktop · Home page' 0 1100 1600)
$c += (Inst 'home_nav' 'home' $navComp 'Nav')
$c += (SoftSection 'home_hero' 'home' 'Hero')
$c += (Txt 'home_h1' 'home_hero' 'See your brand on social, clearly.' 40 $ink 'SemiBold')
$c += (Txt 'home_sub' 'home_hero' 'Pay as a guest, paste your profile URL, get an XLSX of profile, posts, and comments.' 16 $mid 'Regular')
$c += (Row 'home_ctas' 'home_hero' 'CTAs' 12)
$c += (Inst 'home_cta1' 'home_ctas' $btnPrimary 'Browse products')
$c += (Inst 'home_cta2' 'home_ctas' $btnSecondary 'How it works')

$c += (Section 'home_what' 'home' 'What is a Brand Audit')
$c += (Txt 'home_what_h' 'home_what' 'What is a Brand Audit?' 24 $ink 'SemiBold')
$c += (Txt 'home_what_p' 'home_what' 'A structured review of your public social profiles and recent content. Profile, posts, and comments in one spreadsheet — not a score or ranking.' 15 $mid 'Regular')

$c += (SoftSection 'home_for' 'home' 'For UMKM')
$c += (Txt 'home_for_h' 'home_for' 'Built for UMKM and SMEs' 24 $ink 'SemiBold')
$c += (Txt 'home_for_p' 'home_for' 'See how your brand shows up on social in one place. Spot gaps, compare channels, plan what to fix before a campaign or handover.' 15 $mid 'Regular')

$c += (Section 'home_incl' 'home' 'Included')
$c += (Txt 'home_incl_h' 'home_incl' 'What you get' 24 $ink 'SemiBold')
$c += (Row 'home_incl_row' 'home_incl' 'Cards' 16)
foreach ($item in @(
  @{ a = 'Profile'; b = 'Username, followers, public profile fields' },
  @{ a = 'Posts' ; b = 'Recent posts with engagement metrics' },
  @{ a = 'Comments'; b = 'Public comments linked to each post' }
)) {
  $id = "hi_$($item.a)"
  $c += @{
    command = 'node.create'; as = $id
    params = @{
      type = 'frame'; name = $item.a
      parent = @{ '$ref' = 'home_incl_row' }
      props = @{
        layout = 'vertical'; gap = 10; padding = 20
        width = 360; height = 140; sizingH = 'fixed'; sizingV = 'fixed'
        fill = $paper; stroke = $line; strokeWeight = 1; cornerRadius = 8
      }
    }
  }
  $c += (Txt "${id}_t" $id $item.a 18 $ink 'SemiBold')
  $c += (Txt "${id}_p" $id $item.b 14 $mid 'Regular')
}

$c += (SoftSection 'home_how' 'home' 'How it works')
$c += (Txt 'home_how_h' 'home_how' 'How it works' 24 $ink 'SemiBold')
$steps = @(
  '1. Choose a platform and pay as a guest.',
  '2. Paste the public profile URL.',
  '3. We audit publicly visible data.',
  '4. Download the XLSX (also emailed).',
  '5. Use the sheets for review or planning.'
)
$si = 0
foreach ($s in $steps) {
  $c += (Txt "home_how_$si" 'home_how' $s 15 $ink 'Regular')
  $si++
}

$c += (Section 'home_prod' 'home' 'Products teaser')
$c += (Txt 'home_prod_h' 'home_prod' 'Our Products' 24 $ink 'SemiBold')
$c += (Txt 'home_prod_p' 'home_prod' 'One audit per platform. Same XLSX format every time.' 15 $mid 'Regular')
$c += (Row 'home_prod_row' 'home_prod' 'Product cards' 12)
foreach ($p in @('Instagram', 'TikTok', 'YouTube')) {
  $id = "hp_$p"
  $c += @{
    command = 'node.create'; as = $id
    params = @{
      type = 'frame'; name = $p
      parent = @{ '$ref' = 'home_prod_row' }
      props = @{
        layout = 'vertical'; gap = 10; padding = 16
        width = 280; sizingH = 'fixed'; sizingV = 'hug'
        fill = $paper; stroke = $line; strokeWeight = 1; cornerRadius = 8
      }
    }
  }
  $c += (Inst "${id}_img" $id $imageComp 'Thumb')
  $c += (Txt "${id}_n" $id "$p audit" 16 $ink 'SemiBold')
  $c += (Txt "${id}_pr" $id 'Rp xxx.xxx' 14 $mid 'Regular')
  $c += (Inst "${id}_btn" $id $btnPrimary 'Add to cart')
}
$c += (Inst 'home_prod_all' 'home_prod' $btnSecondary 'See all products')

$c += (SoftSection 'home_ft' 'home' 'Footer')
$c += (Txt 'home_ft_t' 'home_ft' 'About Us   ·   Contact   ·   Our Products' 13 $mid 'Regular')

# ========== ABOUT ==========
$c += (PageFrame 'about' 'Desktop · About Us' 1400 1100 1300)
$c += (Inst 'about_nav' 'about' $navComp 'Nav')
$c += (Section 'about_intro' 'about' 'Intro')
$c += (Txt 'about_h' 'about_intro' 'About Us' 36 $ink 'SemiBold')
$c += (Txt 'about_p' 'about_intro' 'We build brand audits for UMKM and SMEs who need clarity, not jargon. A practical spreadsheet you can open, filter, and act on. Public data from major social platforms — honest output, plain language.' 15 $mid 'Regular')

$c += (SoftSection 'about_def' 'about' 'Definition')
$c += (Txt 'about_def_h' 'about_def' 'What is a Brand Audit?' 22 $ink 'SemiBold')
$c += (Txt 'about_def_p' 'about_def' 'A structured review of public social profiles and recent content. Profile, posts, and comments in one file. A snapshot of what is visible online — not a score.' 15 $mid 'Regular')

$c += (Section 'about_for' 'about' 'Audience')
$c += (Txt 'about_for_h' 'about_for' 'What is it for?' 22 $ink 'SemiBold')
$c += (Txt 'about_for_p' 'about_for' 'UMKM and SMEs who want to see how they show up on social in one place. Useful before campaigns, handovers, or when you manage several accounts.' 15 $mid 'Regular')

$c += (SoftSection 'about_svc' 'about' 'Services')
$c += (Txt 'about_svc_h' 'about_svc' 'Services we provide' 22 $ink 'SemiBold')
foreach ($s in @(
  'Social profile audit on supported platforms',
  'Recent posts export for the profile you submit',
  'Comments export where publicly available',
  'Delivery as XLSX (Profile, Posts, Comments)',
  'Guest checkout — no account required to start'
)) {
  $c += (Txt "about_svc_$($s.Substring(0,8))" 'about_svc' "•  $s" 15 $ink 'Regular')
}

$c += (Section 'about_how' 'about' 'Steps')
$c += (Txt 'about_how_h' 'about_how' 'How it works' 22 $ink 'SemiBold')
$si = 0
foreach ($s in $steps) {
  $c += (Txt "about_how_$si" 'about_how' $s 15 $ink 'Regular')
  $si++
}
$c += (Inst 'about_cta' 'about_how' $btnPrimary 'See Our Products')

# ========== CONTACT ==========
$c += (PageFrame 'contact' 'Desktop · Contact' 2800 1100 1000)
$c += (Inst 'contact_nav' 'contact' $navComp 'Nav')
$c += (Section 'contact_intro' 'contact' 'Intro')
$c += (Txt 'contact_h' 'contact_intro' 'Contact' 36 $ink 'SemiBold')
$c += (Txt 'contact_p' 'contact_intro' 'Questions about an order, a URL, or a platform? Send a message. Include your order reference if you already paid.' 15 $mid 'Regular')

$c += (SoftSection 'contact_form' 'contact' 'Form')
$c += (Txt 'contact_l1' 'contact_form' 'Name (optional)' 12 $mid 'Medium')
$c += (Inst 'contact_i1' 'contact_form' $inputComp 'Name')
$c += (Txt 'contact_l2' 'contact_form' 'Email' 12 $mid 'Medium')
$c += (Inst 'contact_i2' 'contact_form' $inputComp 'Email')
$c += (Txt 'contact_l3' 'contact_form' 'Order id (optional)' 12 $mid 'Medium')
$c += (Inst 'contact_i3' 'contact_form' $inputComp 'Order id')
$c += (Txt 'contact_l4' 'contact_form' 'Message' 12 $mid 'Medium')
$c += @{
  command = 'node.create'; as = 'contact_msg'
  params = @{
    type = 'frame'; name = 'Message'
    parent = @{ '$ref' = 'contact_form' }
    props = @{
      width = 560; height = 140; fill = $paper; stroke = $line; strokeWeight = 1
      cornerRadius = 6; padding = 12; layout = 'vertical'
    }
  }
}
$c += (Txt 'contact_msg_ph' 'contact_msg' 'Describe your question…' 14 $mid 'Regular')
$c += (Inst 'contact_send' 'contact_form' $btnPrimary 'Send message')

# ========== OUR PRODUCTS ==========
$c += (PageFrame 'prod' 'Desktop · Our Products' 4200 1100 1400)
$c += (Inst 'prod_nav' 'prod' $navComp 'Nav')
$c += (Section 'prod_intro' 'prod' 'Intro')
$c += (Txt 'prod_h' 'prod_intro' 'Our Products' 36 $ink 'SemiBold')
$c += (Txt 'prod_p' 'prod_intro' 'One audit per platform. Same deliverable: Profile, Posts, and Comments in XLSX.' 15 $mid 'Regular')

$c += (SoftSection 'prod_grid_wrap' 'prod' 'Listing')
$c += (Txt 'prod_grid_h' 'prod_grid_wrap' 'Platform audits' 20 $ink 'SemiBold')
$c += (Row 'prod_r1' 'prod_grid_wrap' 'Row1' 16)
$c += (Row 'prod_r2' 'prod_grid_wrap' 'Row2' 16)

$products = @(
  @{ n = 'YouTube'; d = 'Channel profile, recent videos, visible comments.'; row = 'prod_r1' },
  @{ n = 'TikTok'; d = 'Public profile and posts for a quick content read.'; row = 'prod_r1' },
  @{ n = 'Threads'; d = 'Profile and posts for how you show up on Threads.'; row = 'prod_r1' },
  @{ n = 'X'; d = 'Profile and post export for timeline review.'; row = 'prod_r2' },
  @{ n = 'Facebook'; d = 'Page or profile plus posts where publicly accessible.'; row = 'prod_r2' },
  @{ n = 'Instagram'; d = 'Public profile and posts for audit and planning.'; row = 'prod_r2' }
)
$pi = 0
foreach ($p in $products) {
  $id = "pc$pi"
  $c += @{
    command = 'node.create'; as = $id
    params = @{
      type = 'frame'; name = "$($p.n) audit"
      parent = @{ '$ref' = $p.row }
      props = @{
        layout = 'vertical'; gap = 10; padding = 16
        width = 360; sizingH = 'fixed'; sizingV = 'hug'
        fill = $paper; stroke = $line; strokeWeight = 1; cornerRadius = 8
      }
    }
  }
  $c += (Inst "${id}_img" $id $imageComp 'Thumb')
  $c += (Txt "${id}_n" $id "$($p.n) audit" 17 $ink 'SemiBold')
  $c += (Txt "${id}_d" $id $p.d 13 $mid 'Regular')
  $c += (Txt "${id}_pr" $id 'Rp xxx.xxx · one-time' 13 $ink 'Medium')
  $c += (Row "${id}_acts" $id 'Actions' 8)
  $c += (Inst "${id}_add" "${id}_acts" $btnPrimary 'Add to cart')
  $c += (Inst "${id}_det" "${id}_acts" $btnSecondary 'Details')
  $pi++
}

$c += (Section 'prod_note' 'prod' 'Note')
$c += (Txt 'prod_note_t' 'prod_note' 'Every audit includes Profile, Posts, and Comments sheets. Estimates for missing views are labeled in the file.' 14 $mid 'Regular')

Write-Host "Commands: $($c.Count)"
$r = Batch 'Website page wireframes' $c 50
if ($r -match '"ok":true') { Write-Host 'BATCH_OK' } else { Write-Host $r; exit 1 }

# Label button instances with node.set where possible
Write-Host (Exec 'file.save' @{ path = $path } 60)

# Spot-check
Send-Fig @{ id=70; method='node.get'; params=@{ id = 1; depth = 1 } } | Select-String 'Desktop ·' -AllMatches
