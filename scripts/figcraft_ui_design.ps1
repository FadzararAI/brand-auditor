# Build archived SnapBrand UI concepts in FigCraft (port 7979).
# Phase 1 uses guest checkout with profile links before payment and report delivery by email.
$ErrorActionPreference = 'Stop'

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
  Send-Fig @{
    id = $id
    method = 'engine.execute'
    timeoutMs = 300000
    params = @{ command = $command; params = $params }
  }
}

function Batch($label, $commands, $id = 1) {
  Exec 'command.batch' @{ label = $label; commands = $commands } $id
}

# Tokens from DESIGN.md
$ink = '#121A1F'
$paper = '#F6F7F4'
$fog = '#E4E8E3'
$white = '#FFFFFF'
$mute = '#5C676F'
$signal = '#0F6E62'
$signalSoft = '#D5EBE6'
$danger = '#A33B3B'

function Frame($as, $name, $x, $y, $w = 1280, $h = 900, $fill = $paper) {
  @{
    command = 'node.create'; as = $as
    params = @{
      type = 'frame'; name = $name
      props = @{
        x = $x; y = $y; width = $w; height = $h
        layout = 'vertical'; gap = 0; padding = 0
        fill = $fill; clip = $true
      }
    }
  }
}

function Box($as, $parent, $name, $props) {
  $p = @{ type = 'frame'; name = $name; props = $props }
  if ($parent) { $p.parent = @{ '$ref' = $parent } }
  @{ command = 'node.create'; as = $as; params = $p }
}

function Txt($as, $parent, $text, $size = 16, $color = $ink, $weight = 400) {
  $style = if ($weight -ge 600) { 'SemiBold' } elseif ($weight -ge 500) { 'Medium' } else { 'Regular' }
  @{
    command = 'node.create'; as = $as
    params = @{
      type = 'text'
      parent = @{ '$ref' = $parent }
      text = $text
      props = @{
        fontSize = $size
        fontStyle = $style
        fill = $color
      }
    }
  }
}

function Nav($parentPrefix, $active) {
  $nav = "${parentPrefix}_nav"
  $cmds = @(
    (Box $nav $parentPrefix 'Nav' @{
      layout = 'horizontal'; gap = 24; padding = 24
      width = 1280; height = 72
      fill = $white
      crossAlign = 'center'
      mainAlign = 'spaceBetween'
    })
    (Txt "${nav}_brand" $nav 'SnapBrand' 20 $ink 600)
    (Box "${nav}_links" $nav 'Links' @{ layout = 'horizontal'; gap = 20; crossAlign = 'center' })
  )
  $items = @('Packages', 'How it works', 'FAQ', 'Support')
  $i = 0
  foreach ($item in $items) {
    $c = if ($item -eq $active) { $signal } else { $mute }
    $cmds += (Txt "${nav}_l$i" "${nav}_links" $item 14 $c 500)
    $i++
  }
  $cmds += (Box "${nav}_cta" $nav 'NavCTA' @{
    layout = 'horizontal'; padding = @(10, 16, 10, 16)
    fill = $ink; cornerRadius = 8; crossAlign = 'center'
  })
  $cmds += (Txt "${nav}_ctat" "${nav}_cta" 'Start audit' 13 $white 500)
  return $cmds
}

# New page for polished UI
$r = Exec 'page.add' @{ name = 'UI Design' } 10
Write-Host $r

$cmds = @()

# --- Color system ---
$cmds += (Frame 'colors' '00 Color system' 0 0 1280 720 $paper)
$cmds += (Box 'colors_inner' 'colors' 'Inner' @{
  layout = 'vertical'; gap = 20; padding = 48; width = 1280
})
$cmds += (Txt 'colors_h' 'colors_inner' 'Color system' 40 $ink 600)
$cmds += (Txt 'colors_sub' 'colors_inner' 'Ink / paper / fog / signal. Accent is scarce.' 16 $mute 400)
$swatches = @(
  @{ n = 'ink'; h = $ink; l = '#FFFFFF' },
  @{ n = 'paper'; h = $paper; l = $ink },
  @{ n = 'fog'; h = $fog; l = $ink },
  @{ n = 'mute'; h = $mute; l = '#FFFFFF' },
  @{ n = 'signal'; h = $signal; l = '#FFFFFF' },
  @{ n = 'signal-soft'; h = $signalSoft; l = $ink },
  @{ n = 'danger'; h = $danger; l = '#FFFFFF' },
  @{ n = 'white'; h = $white; l = $ink }
)
$cmds += (Box 'swrow' 'colors_inner' 'Swatches' @{ layout = 'horizontal'; gap = 12 })
$si = 0
foreach ($s in $swatches) {
  $id = "sw$si"
  $cmds += (Box $id 'swrow' $s.n @{
    layout = 'vertical'; gap = 8; padding = 16; width = 140; height = 120
    fill = $s.h; cornerRadius = 12
  })
  $cmds += (Txt "${id}_n" $id $s.n 14 $s.l 600)
  $cmds += (Txt "${id}_h" $id $s.h 12 $s.l 400)
  $si++
}

# --- Landing ---
$cmds += (Frame 'land' '01 Landing' 1400 0)
$cmds += (Nav 'land' '')
$cmds += (Box 'land_hero' 'land' 'Hero' @{
  layout = 'vertical'; gap = 24; padding = @(96, 64, 64, 64)
  width = 1280
})
$cmds += (Txt 'land_brand' 'land_hero' 'SnapBrand' 56 $ink 600)
$cmds += (Txt 'land_h' 'land_hero' 'See how your brand shows up on social — before you plan the next move.' 28 $ink 400)
$cmds += (Txt 'land_p' 'land_hero' 'Get a PDF assessment of social media performance with growth recommendations and supporting Excel data.' 16 $mute 400)
$cmds += (Box 'land_ctas' 'land_hero' 'CTAs' @{ layout = 'horizontal'; gap = 12 })
$cmds += (Box 'land_pbtn' 'land_ctas' 'Primary' @{
  layout = 'horizontal'; padding = @(14, 22, 14, 22)
  fill = $signal; cornerRadius = 8
})
$cmds += (Txt 'land_pbtnt' 'land_pbtn' 'Browse packages' 15 $white 500)
$cmds += (Box 'land_sbtn' 'land_ctas' 'Secondary' @{
  layout = 'horizontal'; padding = @(14, 22, 14, 22)
  fill = $white; cornerRadius = 8; stroke = $fog; strokeWeight = 1
})
$cmds += (Txt 'land_sbtnt' 'land_sbtn' 'How it works' 15 $ink 500)
$cmds += (Box 'land_band' 'land' 'Band' @{
  layout = 'horizontal'; gap = 32; padding = 48; width = 1280; fill = $fog
})
foreach ($plat in @('YouTube', 'TikTok', 'Threads', 'X', 'Facebook', 'Instagram')) {
  $cmds += (Txt "land_pl_$plat" 'land_band' $plat 14 $ink 500)
}

# --- Packages ---
$cmds += (Frame 'pkg' '02 Packages' 2800 0)
$cmds += (Nav 'pkg' 'Packages')
$cmds += (Box 'pkg_inner' 'pkg' 'Inner' @{
  layout = 'vertical'; gap = 28; padding = 48; width = 1280
})
$cmds += (Txt 'pkg_h' 'pkg_inner' 'Choose platforms' 36 $ink 600)
$cmds += (Txt 'pkg_p' 'pkg_inner' 'Each audit includes a PDF performance report, growth recommendations, and supporting Excel data.' 16 $mute 400)
$cmds += (Box 'pkg_grid' 'pkg_inner' 'Grid' @{ layout = 'horizontal'; gap = 16 })
$platforms = @(
  @{ n = 'YouTube'; price = 'Rp 149.000' },
  @{ n = 'TikTok'; price = 'Rp 149.000' },
  @{ n = 'Threads'; price = 'Rp 129.000' },
  @{ n = 'X'; price = 'Rp 129.000' },
  @{ n = 'Facebook'; price = 'Rp 129.000' },
  @{ n = 'Instagram'; price = 'Rp 149.000' }
)
$pi = 0
foreach ($pl in $platforms) {
  $id = "pc$pi"
  $cmds += (Box $id 'pkg_grid' $pl.n @{
    layout = 'vertical'; gap = 12; padding = 20; width = 190; height = 200
    fill = $white; cornerRadius = 12; stroke = $fog; strokeWeight = 1
  })
  $cmds += (Txt "${id}_n" $id $pl.n 18 $ink 600)
  $cmds += (Txt "${id}_pr" $id $pl.price 14 $mute 400)
  $cmds += (Box "${id}_btn" $id 'Add' @{
    layout = 'horizontal'; padding = @(10, 14, 10, 14)
    fill = $ink; cornerRadius = 8
  })
  $cmds += (Txt "${id}_btnt" "${id}_btn" 'Add to cart' 13 $white 500)
  $pi++
}

# --- Cart ---
$cmds += (Frame 'cart' '03 Cart' 4200 0)
$cmds += (Nav 'cart' '')
$cmds += (Box 'cart_inner' 'cart' 'Inner' @{
  layout = 'vertical'; gap = 24; padding = 48; width = 720
})
$cmds += (Txt 'cart_h' 'cart_inner' 'Cart' 36 $ink 600)
foreach ($line in @(
  @{ n = 'Instagram audit'; p = 'Rp 149.000' },
  @{ n = 'TikTok audit'; p = 'Rp 149.000' }
)) {
  $lid = "line_$($line.n -replace '\s','_')"
  $cmds += (Box $lid 'cart_inner' $line.n @{
    layout = 'horizontal'; mainAlign = 'spaceBetween'; padding = 16
    fill = $white; cornerRadius = 12; stroke = $fog; strokeWeight = 1; width = 640
  })
  $cmds += (Txt "${lid}_n" $lid $line.n 16 $ink 500)
  $cmds += (Txt "${lid}_p" $lid $line.p 16 $mute 400)
}
$cmds += (Txt 'cart_tot' 'cart_inner' 'Total  Rp 298.000' 18 $ink 600)
$cmds += (Box 'cart_btn' 'cart_inner' 'Checkout' @{
  layout = 'horizontal'; padding = @(14, 22, 14, 22)
  fill = $signal; cornerRadius = 8
})
$cmds += (Txt 'cart_btnt' 'cart_btn' 'Checkout as guest' 15 $white 500)

# --- Guest checkout ---
$cmds += (Frame 'chk' '04 Guest checkout' 0 1000)
$cmds += (Nav 'chk' '')
$cmds += (Box 'chk_inner' 'chk' 'Inner' @{
  layout = 'horizontal'; gap = 40; padding = 48; width = 1280
})
$cmds += (Box 'chk_form' 'chk_inner' 'Form' @{
  layout = 'vertical'; gap = 16; width = 520
})
$cmds += (Txt 'chk_h' 'chk_form' 'Guest checkout' 32 $ink 600)
$cmds += (Txt 'chk_help' 'chk_form' 'We email the PDF audit and supporting Excel data to this address.' 14 $mute 400)
$cmds += (Txt 'chk_lab' 'chk_form' 'Email' 13 $mute 500)
$cmds += (Box 'chk_input' 'chk_form' 'EmailField' @{
  layout = 'horizontal'; padding = 14; width = 480; height = 48
  fill = $fog; cornerRadius = 8
})
$cmds += (Txt 'chk_ph' 'chk_input' 'you@brand.com' 15 $mute 400)
$cmds += (Box 'chk_pay' 'chk_form' 'Pay' @{
  layout = 'horizontal'; padding = @(14, 22, 14, 22)
  fill = $ink; cornerRadius = 8
})
$cmds += (Txt 'chk_payt' 'chk_pay' 'Pay now' 15 $white 500)
$cmds += (Box 'chk_sum' 'chk_inner' 'Summary' @{
  layout = 'vertical'; gap = 12; padding = 24; width = 360
  fill = $white; cornerRadius = 12; stroke = $fog; strokeWeight = 1
})
$cmds += (Txt 'chk_sh' 'chk_sum' 'Order' 18 $ink 600)
$cmds += (Txt 'chk_si' 'chk_sum' "Instagram audit`nTikTok audit`n`nTotal  Rp 298.000" 15 $mute 400)

# --- Payment success ---
$cmds += (Frame 'ok' '05 Payment success' 1400 1000)
$cmds += (Nav 'ok' '')
$cmds += (Box 'ok_inner' 'ok' 'Inner' @{
  layout = 'vertical'; gap = 20; padding = 96; width = 720
})
$cmds += (Box 'ok_badge' 'ok_inner' 'Badge' @{
  layout = 'horizontal'; padding = @(8, 12, 8, 12)
  fill = $signalSoft; cornerRadius = 8
})
$cmds += (Txt 'ok_badget' 'ok_badge' 'Paid' 13 $signal 600)
$cmds += (Txt 'ok_h' 'ok_inner' 'Payment received' 36 $ink 600)
$cmds += (Txt 'ok_p' 'ok_inner' 'Next: paste the public profile links for each platform you bought.' 16 $mute 400)
$cmds += (Box 'ok_btn' 'ok_inner' 'Continue' @{
  layout = 'horizontal'; padding = @(14, 22, 14, 22)
  fill = $signal; cornerRadius = 8
})
$cmds += (Txt 'ok_btnt' 'ok_btn' 'Enter brand links' 15 $white 500)

# --- Enter links ---
$cmds += (Frame 'links' '06 Enter brand links' 2800 1000)
$cmds += (Nav 'links' '')
$cmds += (Box 'links_inner' 'links' 'Inner' @{
  layout = 'vertical'; gap = 20; padding = 48; width = 720
})
$cmds += (Txt 'links_h' 'links_inner' 'Brand profile links' 32 $ink 600)
$cmds += (Txt 'links_p' 'links_inner' 'Only platforms in your order. Use the public profile URL.' 15 $mute 400)
foreach ($f in @(
  @{ lab = 'Instagram'; ph = 'https://www.instagram.com/yourbrand/' },
  @{ lab = 'TikTok'; ph = 'https://www.tiktok.com/@yourbrand' }
)) {
  $fid = "lf_$($f.lab)"
  $cmds += (Txt "${fid}_lab" 'links_inner' $f.lab 13 $mute 500)
  $cmds += (Box $fid 'links_inner' $f.lab @{
    layout = 'horizontal'; padding = 14; width = 640; height = 48
    fill = $fog; cornerRadius = 8
  })
  $cmds += (Txt "${fid}_ph" $fid $f.ph 14 $mute 400)
}
$cmds += (Box 'links_btn' 'links_inner' 'Start' @{
  layout = 'horizontal'; padding = @(14, 22, 14, 22)
  fill = $ink; cornerRadius = 8
})
$cmds += (Txt 'links_btnt' 'links_btn' 'Start audit' 15 $white 500)

# --- Progress ---
$cmds += (Frame 'prog' '07 Audit progress' 4200 1000)
$cmds += (Nav 'prog' '')
$cmds += (Box 'prog_inner' 'prog' 'Inner' @{
  layout = 'vertical'; gap = 20; padding = 48; width = 720
})
$cmds += (Txt 'prog_h' 'prog_inner' 'Collecting your audit' 32 $ink 600)
$cmds += (Txt 'prog_p' 'prog_inner' 'We are reviewing your social media performance.' 15 $mute 400)
foreach ($st in @(
  @{ n = 'Instagram'; s = 'Running'; c = $signal },
  @{ n = 'TikTok'; s = 'Queued'; c = $mute }
)) {
  $sid = "st_$($st.n)"
  $cmds += (Box $sid 'prog_inner' $st.n @{
    layout = 'horizontal'; mainAlign = 'spaceBetween'; padding = 16; width = 640
    fill = $white; cornerRadius = 12; stroke = $fog; strokeWeight = 1
  })
  $cmds += (Txt "${sid}_n" $sid $st.n 16 $ink 500)
  $cmds += (Txt "${sid}_s" $sid $st.s 14 $st.c 600)
}
$cmds += (Box 'prog_bar' 'prog_inner' 'Bar' @{
  layout = 'horizontal'; width = 640; height = 8; fill = $fog; cornerRadius = 4
})
$cmds += (Box 'prog_fill' 'prog_bar' 'Fill' @{
  width = 280; height = 8; fill = $signal; cornerRadius = 4
})

# --- Results ---
$cmds += (Frame 'res' '08 Results' 0 2000)
$cmds += (Nav 'res' '')
$cmds += (Box 'res_inner' 'res' 'Inner' @{
  layout = 'vertical'; gap = 20; padding = 48; width = 720
})
$cmds += (Txt 'res_h' 'res_inner' 'Your audit is ready' 36 $ink 600)
$cmds += (Txt 'res_p' 'res_inner' 'Your PDF audit explains what is working and recommends practical next steps.' 15 $mute 400)
$cmds += (Box 'res_btn' 'res_inner' 'Download' @{
  layout = 'horizontal'; padding = @(14, 22, 14, 22)
  fill = $signal; cornerRadius = 8
})
$cmds += (Txt 'res_btnt' 'res_btn' 'Download report' 15 $white 500)
$cmds += (Box 'res_pdf' 'res_inner' 'Supporting data' @{
  layout = 'vertical'; gap = 8; padding = 20; width = 640
  fill = $fog; cornerRadius = 12
})
$cmds += (Txt 'res_pdfh' 'res_pdf' 'Supporting Excel workbook' 16 $ink 600)
$cmds += (Txt 'res_pdfp' 'res_pdf' 'The workbook contains supporting data for the audit.' 14 $mute 400)

# --- How it works ---
$cmds += (Frame 'how' '09 How it works' 1400 2000)
$cmds += (Nav 'how' 'How it works')
$cmds += (Box 'how_inner' 'how' 'Inner' @{
  layout = 'vertical'; gap = 24; padding = 48; width = 800
})
$cmds += (Txt 'how_h' 'how_inner' 'How an audit works' 36 $ink 600)
$steps = @(
  'Choose the platforms you want to audit.',
  'Share public profile links and pay as a guest.',
  'We assess your social media performance and identify what to improve.',
  'Get the PDF audit and supporting Excel data by email.'
)
$si2 = 1
foreach ($step in $steps) {
  $cmds += (Txt "how_s$si2" 'how_inner' "$si2. $step" 18 $ink 400)
  $si2++
}

# --- FAQ ---
$cmds += (Frame 'faq' '10 FAQ' 2800 2000)
$cmds += (Nav 'faq' 'FAQ')
$cmds += (Box 'faq_inner' 'faq' 'Inner' @{
  layout = 'vertical'; gap = 20; padding = 48; width = 800
})
$cmds += (Txt 'faq_h' 'faq_inner' 'FAQ' 36 $ink 600)
$faqs = @(
  @{ q = 'Do I need to log in to Instagram or TikTok?'; a = 'No. Phase 1 uses public pages only.' },
  @{ q = 'Why are some impressions estimated?'; a = 'Static Instagram posts often hide views. We use tiered follower rates and label the method.' },
  @{ q = 'What will I receive?'; a = 'A PDF audit with growth recommendations and supporting Excel data.' }
)
$fi = 0
foreach ($f in $faqs) {
  $cmds += (Txt "faq_q$fi" 'faq_inner' $f.q 18 $ink 600)
  $cmds += (Txt "faq_a$fi" 'faq_inner' $f.a 15 $mute 400)
  $fi++
}

# --- Support ---
$cmds += (Frame 'sup' '11 Support' 4200 2000)
$cmds += (Nav 'sup' 'Support')
$cmds += (Box 'sup_inner' 'sup' 'Inner' @{
  layout = 'vertical'; gap = 16; padding = 48; width = 640
})
$cmds += (Txt 'sup_h' 'sup_inner' 'Support' 36 $ink 600)
$cmds += (Txt 'sup_p' 'sup_inner' 'Questions about your audit? Email us with your order reference.' 16 $mute 400)
$cmds += (Txt 'sup_lab' 'sup_inner' 'Message' 13 $mute 500)
$cmds += (Box 'sup_area' 'sup_inner' 'Message' @{
  layout = 'vertical'; padding = 14; width = 560; height = 140
  fill = $fog; cornerRadius = 8
})
$cmds += (Txt 'sup_ph' 'sup_area' 'Describe what went wrong…' 14 $mute 400)
$cmds += (Box 'sup_btn' 'sup_inner' 'Send' @{
  layout = 'horizontal'; padding = @(14, 22, 14, 22)
  fill = $ink; cornerRadius = 8
})
$cmds += (Txt 'sup_btnt' 'sup_btn' 'Send message' 15 $white 500)

# --- Phase 2 Login / Register / Orders ---
$cmds += (Frame 'login' '12 Login Phase2' 0 3000)
$cmds += (Nav 'login' '')
$cmds += (Box 'login_inner' 'login' 'Inner' @{ layout = 'vertical'; gap = 16; padding = 96; width = 480 })
$cmds += (Txt 'login_tag' 'login_inner' 'Phase 2' 13 $signal 600)
$cmds += (Txt 'login_h' 'login_inner' 'Sign in' 32 $ink 600)
$cmds += (Box 'login_in' 'login_inner' 'Email' @{ layout = 'horizontal'; padding = 14; width = 400; height = 48; fill = $fog; cornerRadius = 8 })
$cmds += (Txt 'login_ph' 'login_in' 'Email' 14 $mute 400)
$cmds += (Box 'login_btn' 'login_inner' 'Go' @{ layout = 'horizontal'; padding = @(14, 22, 14, 22); fill = $signal; cornerRadius = 8 })
$cmds += (Txt 'login_btnt' 'login_btn' 'Sign in' 15 $white 500)

$cmds += (Frame 'reg' '13 Register Phase2' 1400 3000)
$cmds += (Nav 'reg' '')
$cmds += (Box 'reg_inner' 'reg' 'Inner' @{ layout = 'vertical'; gap = 16; padding = 96; width = 480 })
$cmds += (Txt 'reg_tag' 'reg_inner' 'Phase 2' 13 $signal 600)
$cmds += (Txt 'reg_h' 'reg_inner' 'Create account' 32 $ink 600)
$cmds += (Box 'reg_in' 'reg_inner' 'Email' @{ layout = 'horizontal'; padding = 14; width = 400; height = 48; fill = $fog; cornerRadius = 8 })
$cmds += (Txt 'reg_ph' 'reg_in' 'Work email' 14 $mute 400)
$cmds += (Box 'reg_btn' 'reg_inner' 'Go' @{ layout = 'horizontal'; padding = @(14, 22, 14, 22); fill = $ink; cornerRadius = 8 })
$cmds += (Txt 'reg_btnt' 'reg_btn' 'Create account' 15 $white 500)

$cmds += (Frame 'ord' '14 Account orders Phase2' 2800 3000)
$cmds += (Nav 'ord' '')
$cmds += (Box 'ord_inner' 'ord' 'Inner' @{ layout = 'vertical'; gap = 16; padding = 48; width = 720 })
$cmds += (Txt 'ord_tag' 'ord_inner' 'Phase 2' 13 $signal 600)
$cmds += (Txt 'ord_h' 'ord_inner' 'Orders' 32 $ink 600)
$cmds += (Box 'ord_row' 'ord_inner' 'Row' @{
  layout = 'horizontal'; mainAlign = 'spaceBetween'; padding = 16; width = 640
  fill = $white; cornerRadius = 12; stroke = $fog; strokeWeight = 1
})
$cmds += (Txt 'ord_rn' 'ord_row' 'Order #1042 · IG + TikTok' 16 $ink 500)
$cmds += (Txt 'ord_rs' 'ord_row' 'Download report' 14 $signal 600)

Write-Host "Commands: $($cmds.Count)"
$r2 = Batch 'UI Design screens' $cmds 20
if ($r2 -match '"ok":true') { Write-Host 'BATCH_OK' } else { Write-Host $r2 }

$out = 'C:\Users\fadza\OneDrive\Dokumen\Projects\brand-auditor\docs\ia\brand-auditor-wireframes.figcraft'
$r3 = Exec 'file.save' @{ path = $out } 30
Write-Host $r3
