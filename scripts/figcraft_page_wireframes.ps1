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

$pageW = 1440

function PageFrame($as, $name, $x, $y, $h = 1400) {
  @{
    command = 'node.create'; as = $as
    params = @{
      type = 'frame'; name = $name; parent = $page
      props = @{
        x = $x; y = $y; width = $pageW; height = $h
        layout = 'vertical'; gap = 0; padding = 0
        fill = $paper; stroke = $line; strokeWeight = 1; clip = $true
        sizingH = 'fixed'; sizingV = 'hug'
      }
    }
  }
}

function Section($as, $parent, $name, $gap = 24) {
  @{
    command = 'node.create'; as = $as
    params = @{
      type = 'frame'; name = $name
      parent = @{ '$ref' = $parent }
      props = @{
        layout = 'vertical'; gap = $gap; padding = @(48, 64, 48, 64)
        width = $pageW; sizingH = 'fixed'; sizingV = 'hug'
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
        layout = 'vertical'; gap = 24; padding = @(48, 64, 48, 64)
        width = $pageW; sizingH = 'fixed'; sizingV = 'hug'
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

# Compact multi-column footer (NN/g utility + sitemap; Notion/Linear density — not Stripe mega)
function Footer($as, $parent) {
  $cmds = @()
  $cmds += @{
    command = 'node.create'; as = $as
    params = @{
      type = 'frame'; name = 'Footer'
      parent = @{ '$ref' = $parent }
      props = @{
        layout = 'vertical'; gap = 28; padding = @(24, 64, 32, 64)
        width = $pageW; sizingH = 'fixed'; sizingV = 'hug'
        fill = $paper
        stroke = $line; strokeWeight = 1; strokeAlign = 'inside'
      }
    }
  }
  $cols = "${as}_cols"
  $cmds += @{
    command = 'node.create'; as = $cols
    params = @{
      type = 'frame'; name = 'Columns'
      parent = @{ '$ref' = $as }
      props = @{
        layout = 'horizontal'; gap = 48; crossAlign = 'min'
        sizingH = 'fill'; sizingV = 'hug'
      }
    }
  }
  $brand = "${as}_brand"
  $cmds += @{
    command = 'node.create'; as = $brand
    params = @{
      type = 'frame'; name = 'Brand'
      parent = @{ '$ref' = $cols }
      props = @{
        layout = 'vertical'; gap = 16
        width = 360; sizingH = 'fixed'; sizingV = 'hug'
      }
    }
  }
  $cmds += @{
    command = 'node.create'; as = "${brand}_logo"
    params = @{
      type = 'rectangle'; name = 'Logo'
      parent = @{ '$ref' = $brand }
      props = @{ width = 48; height = 48; fill = $ink; cornerRadius = 8 }
    }
  }
  $cmds += (Txt "${brand}_n" $brand 'SnapBrand' 20 $ink 'SemiBold')
  $cmds += (Txt "${brand}_t" $brand 'See your brand on social, clearly. Brand audits for UMKM and SMEs.' 15 $mid 'Regular')
  $ci = 0
  foreach ($col in @(
    @{ name = 'PRODUCT'; links = @('Our Products', 'How it works') },
    @{ name = 'COMPANY'; links = @('About Us', 'Contact') },
    @{ name = 'LEGAL'; links = @('Privacy', 'Terms', 'FAQ') }
  )) {
    $cid = "${as}_c$ci"
    $cmds += @{
      command = 'node.create'; as = $cid
      params = @{
        type = 'frame'; name = $col.name
        parent = @{ '$ref' = $cols }
        props = @{
          layout = 'vertical'; gap = 14
          sizingH = 'fill'; sizingV = 'hug'
        }
      }
    }
    $cmds += (Txt "${cid}_h" $cid $col.name 13 $mid 'SemiBold')
    $li = 0
    foreach ($link in $col.links) {
      $cmds += (Txt "${cid}_l$li" $cid $link 16 $ink 'Regular')
      $li++
    }
    $ci++
  }
  $cmds += @{
    command = 'node.create'; as = "${as}_div"
    params = @{
      type = 'rectangle'; name = 'Divider'
      parent = @{ '$ref' = $as }
      props = @{
        height = 1; sizingH = 'fill'; sizingV = 'fixed'
        fill = $line
      }
    }
  }
  $util = "${as}_util"
  $cmds += @{
    command = 'node.create'; as = $util
    params = @{
      type = 'frame'; name = 'Utility'
      parent = @{ '$ref' = $as }
      props = @{
        layout = 'horizontal'; gap = 24; crossAlign = 'center'; mainAlign = 'space-between'
        sizingH = 'fill'; sizingV = 'hug'
      }
    }
  }
  $cmds += (Txt "${util}_c" $util '(c) 2026 SnapBrand' 14 $mid 'Regular')
  $cmds += (Txt "${util}_l" $util 'Privacy   ·   Terms   ·   Contact' 14 $mid 'Regular')
  return $cmds
}

$c = @()

# ========== HOME ==========
$c += (PageFrame 'home' 'Desktop · Home page' 0 1000 1600)
$c += (Inst 'home_nav' 'home' $navComp 'Nav')
$c += (SoftSection 'home_hero' 'home' 'Hero')
$c += (Txt 'home_h1' 'home_hero' 'See your brand on social, clearly.' 40 $ink 'SemiBold')
$c += (Txt 'home_sub' 'home_hero' 'Choose a platform and share your public profile. Get a PDF brand audit with growth recommendations and supporting Excel data by email.' 16 $mid 'Regular')
$c += (Row 'home_ctas' 'home_hero' 'CTAs' 12)
$c += (Inst 'home_cta1' 'home_ctas' $btnPrimary 'Check Our Products')
$c += (Inst 'home_cta2' 'home_ctas' $btnSecondary 'About Us')

$c += (Section 'home_what' 'home' 'What is a Brand Audit')
$c += (Txt 'home_what_h' 'home_what' 'What is a Brand Audit?' 24 $ink 'SemiBold')
$c += (Txt 'home_what_p' 'home_what' 'A review of how your brand is doing on social media, with suggestions for what to improve next.' 15 $mid 'Regular')

$c += (SoftSection 'home_for' 'home' 'For UMKM')
$c += (Txt 'home_for_h' 'home_for' 'Built for UMKM and SMEs' 24 $ink 'SemiBold')
$c += (Txt 'home_for_p' 'home_for' 'See how your brand shows up on social in one place. Spot gaps, compare channels, plan what to fix before a campaign or handover.' 15 $mid 'Regular')

$c += (Section 'home_incl' 'home' 'Included')
$c += (Txt 'home_incl_h' 'home_incl' 'What you get' 24 $ink 'SemiBold')
$c += (Row 'home_incl_row' 'home_incl' 'Cards' 16)
foreach ($item in @(
  @{ a = 'Performance assessment'; b = 'See which posts draw engagement and what could improve.' },
  @{ a = 'Growth recommendations'; b = 'Practical next steps based on findings from the audit.' },
  @{ a = 'Audience feedback'; b = 'Understand how people respond to your brand.' }
)) {
  $id = "hi_$($item.a)"
  $c += @{
    command = 'node.create'; as = $id
    params = @{
      type = 'frame'; name = $item.a
      parent = @{ '$ref' = 'home_incl_row' }
      props = @{
        layout = 'vertical'; gap = 14; padding = 28
        width = 400; height = 180; sizingH = 'fixed'; sizingV = 'fixed'
        fill = $paper; stroke = $line; strokeWeight = 1; cornerRadius = 8
      }
    }
  }
  $c += (Txt "${id}_t" $id $item.a 20 $ink 'SemiBold')
  $c += (Txt "${id}_p" $id $item.b 15 $mid 'Regular')
}

$c += (SoftSection 'home_how' 'home' 'How it works')
$c += (Txt 'home_how_h' 'home_how' 'How it works' 24 $ink 'SemiBold')
$flowSteps = @(
  @{ t = 'Choose a platform'; d = 'One or several' },
  @{ t = 'Paste profile URL'; d = 'Public link only' },
  @{ t = 'We audit'; d = 'Assess how you are doing' },
  @{ t = 'Get your report'; d = 'PDF and Excel by email' },
  @{ t = 'Review and plan'; d = 'Use it with your team' }
)
$c += (Row 'home_flow' 'home_how' 'Flow' 16)
$fi = 0
foreach ($s in $flowSteps) {
  $id = "hf_$fi"
  $c += @{
    command = 'node.create'; as = $id
    params = @{
      type = 'frame'; name = $s.t
      parent = @{ '$ref' = 'home_flow' }
      props = @{
        layout = 'vertical'; gap = 12; padding = 20
        width = 220; height = 140; sizingH = 'fixed'; sizingV = 'fixed'
        fill = $paper; stroke = $line; strokeWeight = 1; cornerRadius = 8
        mainAlign = 'center'; crossAlign = 'center'
      }
    }
  }
  $c += (Txt "${id}_t" $id $s.t 16 $ink 'SemiBold')
  $c += (Txt "${id}_d" $id $s.d 13 $mid 'Regular')
  if ($fi -lt $flowSteps.Count - 1) {
    $c += (Txt "hf_arrow_$fi" 'home_flow' '>' 28 $mid 'SemiBold')
  }
  $fi++
}
$c += (Inst 'home_try' 'home_how' $btnPrimary 'Try It Out Yourself!')
$c += (Footer 'home_ft' 'home')

# ========== ABOUT ==========
$c += (PageFrame 'about' 'Desktop · About Us' 1600 1000 1400)
$c += (Inst 'about_nav' 'about' $navComp 'Nav')
$c += (Section 'about_intro' 'about' 'Intro')
$c += (Txt 'about_h' 'about_intro' 'About Us' 36 $ink 'SemiBold')
$c += (Txt 'about_p' 'about_intro' 'We help small businesses assess their social media performance and get practical recommendations to grow.' 15 $mid 'Regular')

$c += (SoftSection 'about_def' 'about' 'Definition')
$c += (Txt 'about_def_h' 'about_def' 'What is a Brand Audit?' 22 $ink 'SemiBold')
$c += (Txt 'about_def_p' 'about_def' 'A PDF report on your social media performance, with practical growth recommendations and supporting Excel data.' 15 $mid 'Regular')

$c += (Section 'about_for' 'about' 'Audience')
$c += (Txt 'about_for_h' 'about_for' 'What is it for?' 22 $ink 'SemiBold')
$c += (Txt 'about_for_p' 'about_for' 'UMKM and SMEs who want to see how they show up on social in one place. Useful before campaigns, handovers, or when you manage several accounts.' 15 $mid 'Regular')

$c += (SoftSection 'about_svc' 'about' 'Services')
$c += (Txt 'about_svc_h' 'about_svc' 'Services we provide' 22 $ink 'SemiBold')
foreach ($s in @(
  'Public profile and performance assessment',
  'Content performance review',
  'Audience feedback',
  'PDF audit and growth recommendations with supporting Excel data',
  'Guest checkout — no account required to start'
)) {
  $c += (Txt "about_svc_$($s.Substring(0,8))" 'about_svc' "•  $s" 15 $ink 'Regular')
}
$c += (Footer 'about_ft' 'about')

# ========== CONTACT ==========
$c += (PageFrame 'contact' 'Desktop · Contact' 3200 1000 1200)
$c += (Inst 'contact_nav' 'contact' $navComp 'Nav')
$c += (Section 'contact_intro' 'contact' 'Intro')
$c += (Txt 'contact_h' 'contact_intro' 'Contact' 36 $ink 'SemiBold')
$c += (Txt 'contact_p' 'contact_intro' 'Questions about an order, a URL, or a platform? Send a message. Include your order reference if you already paid.' 15 $mid 'Regular')

$c += (SoftSection 'contact_form' 'contact' 'Form')
# Field names live on the Input Label — no duplicate text above
foreach ($field in @('Email address', 'Confirm email address', 'Subject')) {
  $id = 'ci_' + ($field -replace '\s','_')
  $c += (Inst $id 'contact_form' $inputComp $field)
}
$c += @{
  command = 'node.create'; as = 'contact_comments'
  params = @{
    type = 'frame'; name = 'Comments'
    parent = @{ '$ref' = 'contact_form' }
    props = @{
      layout = 'vertical'; gap = 8
      width = 560; sizingH = 'fixed'; sizingV = 'hug'
    }
  }
}
$c += (Txt 'contact_comments_label' 'contact_comments' 'Comments' 14 $ink 'Medium')
$c += @{
  command = 'node.create'; as = 'contact_comments_field'
  params = @{
    type = 'frame'; name = 'Field'
    parent = @{ '$ref' = 'contact_comments' }
    props = @{
      layout = 'vertical'; padding = 12
      width = 560; height = 140; sizingH = 'fixed'; sizingV = 'fixed'
      fill = $paper; stroke = $line; strokeWeight = 1; cornerRadius = 6
    }
  }
}
$c += (Inst 'contact_send' 'contact_form' $btnPrimary 'Send message')
$c += (Footer 'contact_ft' 'contact')

# ========== OUR PRODUCTS ==========
$c += (PageFrame 'prod' 'Desktop · Our Products' 4800 1000 1600)
$c += (Inst 'prod_nav' 'prod' $navComp 'Nav')
$c += (Section 'prod_intro' 'prod' 'Intro')
$c += (Txt 'prod_h' 'prod_intro' 'Our Products' 36 $ink 'SemiBold')
$c += (Txt 'prod_p' 'prod_intro' 'One audit per platform. Each includes a PDF performance report, growth recommendations, and supporting Excel data.' 15 $mid 'Regular')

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
  $c += (Inst "${id}_buy" "${id}_acts" $btnPrimary 'Buy')
  $c += (Inst "${id}_cart" "${id}_acts" $btnSecondary 'Add to Cart')
  $pi++
}

$c += (Section 'prod_note' 'prod' 'Note')
$c += (Txt 'prod_note_t' 'prod_note' 'Supporting Excel data is included with each PDF audit.' 14 $mid 'Regular')
$c += (Footer 'prod_ft' 'prod')

Write-Host "Commands: $($c.Count)"
$r = Batch 'Website page wireframes' $c 50
if ($r -match '"ok":true') { Write-Host 'BATCH_OK' } else { Write-Host $r; exit 1 }

# Label button instances with node.set where possible
Write-Host (Exec 'file.save' @{ path = $path } 60)

# Spot-check
Send-Fig @{ id=70; method='node.get'; params=@{ id = 1; depth = 1 } } | Select-String 'Desktop ·' -AllMatches
