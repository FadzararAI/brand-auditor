# Complete GREYSCALE wireframes for SnapBrand (FigCraft :7979)
# Structural layouts — not the colored UI Design page.
# References: Social Audit Pro / Pulzari (audit product pages),
# Stripe (focused checkout), SaaS multi-SKU cart (New Relic-style catalogue).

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
  Send-Fig @{ id = $id; method = 'engine.execute'; timeoutMs = 300000; params = @{ command = $command; params = $params } }
}

function Batch($label, $commands, $id = 1) {
  Exec 'command.batch' @{ label = $label; commands = $commands } $id
}

# Greyscale wireframe palette
$ink = '#222222'
$mid = '#666666'
$line = '#CCCCCC'
$fill = '#EEEEEE'
$bg = '#FFFFFF'
$soft = '#F5F5F5'

function Frame($as, $name, $x, $y, $w = 1280, $h = 1100) {
  @{
    command = 'node.create'; as = $as
    params = @{
      type = 'frame'; name = $name
      props = @{
        x = $x; y = $y; width = $w; height = $h
        layout = 'vertical'; gap = 0; padding = 0
        fill = $bg; clip = $true; stroke = $line; strokeWeight = 1
      }
    }
  }
}

function Box($as, $parent, $name, $props) {
  $p = @{ type = 'frame'; name = $name; props = $props }
  if ($parent) { $p.parent = @{ '$ref' = $parent } }
  @{ command = 'node.create'; as = $as; params = $p }
}

function Txt($as, $parent, $text, $size = 14, $color = $ink, $style = 'Regular') {
  @{
    command = 'node.create'; as = $as
    params = @{
      type = 'text'
      parent = @{ '$ref' = $parent }
      text = $text
      props = @{ fontSize = $size; fontStyle = $style; fill = $color }
    }
  }
}

function Rect($as, $parent, $name, $w, $h, $fillColor = $fill) {
  Box $as $parent $name @{ width = $w; height = $h; fill = $fillColor; cornerRadius = 4 }
}

function SiteNav($prefix) {
  $nav = "${prefix}_nav"
  @(
    (Box $nav $prefix 'NAV' @{
      layout = 'horizontal'; gap = 16; padding = 20; width = 1280; height = 64
      fill = $soft; stroke = $line; strokeWeight = 1
      crossAlign = 'center'; mainAlign = 'spaceBetween'
    })
    (Txt "${nav}_logo" $nav 'SnapBrand' 16 $ink 'SemiBold')
    (Box "${nav}_links" $nav 'Links' @{ layout = 'horizontal'; gap = 16; crossAlign = 'center' })
    (Txt "${nav}_l0" "${nav}_links" 'Products' 13 $mid 'Regular')
    (Txt "${nav}_l1" "${nav}_links" 'How it works' 13 $mid 'Regular')
    (Txt "${nav}_l2" "${nav}_links" 'FAQ' 13 $mid 'Regular')
    (Txt "${nav}_l3" "${nav}_links" 'Support' 13 $mid 'Regular')
    (Txt "${nav}_l4" "${nav}_links" 'Cart (2)' 13 $ink 'Medium')
    (Box "${nav}_cta" $nav 'CTA' @{
      layout = 'horizontal'; padding = @(8, 14, 8, 14); fill = $ink; cornerRadius = 4
    })
    (Txt "${nav}_ctat" "${nav}_cta" '[ Start audit ]' 12 $bg 'Medium')
  )
}

function CheckoutNav($prefix) {
  $nav = "${prefix}_nav"
  @(
    (Box $nav $prefix 'CHECKOUT_NAV' @{
      layout = 'horizontal'; gap = 16; padding = 20; width = 1280; height = 56
      fill = $soft; crossAlign = 'center'; mainAlign = 'spaceBetween'
    })
    (Txt "${nav}_logo" $nav 'SnapBrand' 14 $ink 'SemiBold')
    (Txt "${nav}_steps" $nav 'Cart  >  Checkout  >  Links  >  Results' 12 $mid 'Regular')
    (Txt "${nav}_secure" $nav 'Secure checkout' 12 $mid 'Regular')
  )
}

function Footer($prefix) {
  $f = "${prefix}_ft"
  @(
    (Box $f $prefix 'FOOTER' @{
      layout = 'horizontal'; gap = 24; padding = 24; width = 1280; height = 72
      fill = $soft; stroke = $line; strokeWeight = 1; mainAlign = 'spaceBetween'
    })
    (Txt "${f}_a" $f 'Privacy' 12 $mid 'Regular')
    (Txt "${f}_b" $f 'Terms' 12 $mid 'Regular')
    (Txt "${f}_c" $f 'Support' 12 $mid 'Regular')
    (Txt "${f}_d" $f '(c) SnapBrand' 12 $mid 'Regular')
  )
}

function Btn($as, $parent, $label, $primary = $true) {
  if ($primary) {
    @(
      (Box $as $parent $label @{
        layout = 'horizontal'; padding = @(10, 16, 10, 16)
        fill = '#222222'; cornerRadius = 4
      })
      (Txt "${as}_t" $as $label 13 '#FFFFFF' 'Medium')
    )
  } else {
    @(
      (Box $as $parent $label @{
        layout = 'horizontal'; padding = @(10, 16, 10, 16)
        fill = '#FFFFFF'; cornerRadius = 4
        stroke = '#CCCCCC'; strokeWeight = 1
      })
      (Txt "${as}_t" $as $label 13 '#222222' 'Medium')
    )
  }
}

# Open file + new Wireframes page
$path = 'C:\Users\fadza\OneDrive\Dokumen\Projects\brand-auditor\docs\ia\brand-auditor-wireframes.figcraft'
Write-Host (Exec 'file.open' @{ path = $path } 1)
Write-Host (Exec 'page.add' @{ name = 'Wireframes Complete' } 2)

$c = @()

# ========== 00 SITEMAP ==========
$c += (Frame 'sm' 'WF 00 Sitemap' 0 0 1440 900)
$c += (Box 'sm_i' 'sm' 'Inner' @{ layout = 'vertical'; gap = 16; padding = 40; width = 1440 })
$c += (Txt 'sm_h' 'sm_i' 'WIREFRAME SITEMAP — SnapBrand' 24 $ink 'SemiBold')
$c += (Txt 'sm_ref' 'sm_i' 'Refs: Social Audit Pro / Pulzari (product), Stripe (focused checkout), SaaS multi-SKU cart' 12 $mid 'Regular')
$c += (Txt 'sm_t' 'sm_i' @"
MARKETING
  Front page (/) → Products (/products) → Product detail (/products/:platform)
  How it works · FAQ · Support

PURCHASE
  Cart → Guest checkout (email + public profile links) → Payment success
  [Empty cart state]

FULFILLMENT
  Review public social media activity
  Assess performance → Email PDF audit, growth recommendations, and supporting Excel data

PHASE 2
  Login · Register · Account / Orders
"@ 14 $ink 'Regular')

# ========== 01 FRONT PAGE ==========
$c += (Frame 'fp' 'WF 01 Front page' 1600 0)
$c += (SiteNav 'fp')
$c += (Box 'fp_hero' 'fp' 'HERO' @{
  layout = 'vertical'; gap = 16; padding = 48; width = 1280; fill = $soft
})
$c += (Txt 'fp_ann' 'fp_hero' '[ annotation: hero — brand name dominant, one CTA ]' 11 $mid 'Regular')
$c += (Txt 'fp_brand' 'fp_hero' 'SnapBrand' 40 $ink 'SemiBold')
$c += (Txt 'fp_h1' 'fp_hero' 'Headline: Audit your brand on social before you plan the next move' 22 $ink 'Regular')
$c += (Txt 'fp_sub' 'fp_hero' 'Get a PDF assessment of social media performance with growth recommendations and supporting Excel data.' 14 $mid 'Regular')
$c += (Box 'fp_ctar' 'fp_hero' 'CTA row' @{ layout = 'horizontal'; gap = 12 })
$c += (Btn 'fp_cta1' 'fp_ctar' '[ Browse products ]' $true)
$c += (Btn 'fp_cta2' 'fp_ctar' '[ How it works ]' $false)
$c += (Box 'fp_incl' 'fp' 'WHATS_INCLUDED' @{
  layout = 'vertical'; gap = 12; padding = 40; width = 1280
})
$c += (Txt 'fp_incl_h' 'fp_incl' 'Section: What you get' 18 $ink 'SemiBold')
$c += (Box 'fp_incl_row' 'fp_incl' 'Blocks' @{ layout = 'horizontal'; gap = 16 })
foreach ($b in @('Performance assessment', 'Recent post analysis', 'Audience feedback', 'Growth recommendations')) {
  $id = "fp_b_$($b.Substring(0,4))"
  $c += (Box $id 'fp_incl_row' $b @{
    layout = 'vertical'; gap = 8; padding = 16; width = 280; height = 100
    fill = $fill; cornerRadius = 4; stroke = $line; strokeWeight = 1
  })
  $c += (Rect "${id}_icon" $id 'icon' 40 40 $line)
  $c += (Txt "${id}_t" $id $b 13 $ink 'Medium')
}
$c += (Box 'fp_prev' 'fp' 'REPORT_PREVIEW' @{
  layout = 'vertical'; gap = 12; padding = 40; width = 1280; fill = $soft
})
$c += (Txt 'fp_prev_h' 'fp_prev' 'Section: Sample PDF audit' 18 $ink 'SemiBold')
$c += (Rect 'fp_prev_box' 'fp_prev' 'PDF audit preview' 640 160 $fill)
$c += (Txt 'fp_prev_l' 'fp_prev' '[ example performance finding and recommended steps ]' 12 $mid 'Regular')
$c += (Box 'fp_plats' 'fp' 'PLATFORMS' @{
  layout = 'vertical'; gap = 12; padding = 40; width = 1280
})
$c += (Txt 'fp_plats_h' 'fp_plats' 'Section: Platforms available' 18 $ink 'SemiBold')
$c += (Txt 'fp_plats_l' 'fp_plats' 'YouTube · TikTok · Threads · X · Facebook · Instagram   [ See products → ]' 14 $mid 'Regular')
$c += (Footer 'fp')

# ========== 02 PRODUCTS / PACKAGES ==========
$c += (Frame 'pr' 'WF 02 Products catalogue' 3200 0)
$c += (SiteNav 'pr')
$c += (Box 'pr_i' 'pr' 'Inner' @{ layout = 'vertical'; gap = 20; padding = 40; width = 1280 })
$c += (Txt 'pr_ann' 'pr_i' '[ annotation: catalogue of platform SKUs — add to cart (Salable / New Relic multi-SKU) ]' 11 $mid 'Regular')
$c += (Txt 'pr_h' 'pr_i' 'Products — Social platform audits' 28 $ink 'SemiBold')
$c += (Txt 'pr_p' 'pr_i' 'Each product = one platform. Add one or many. Same deliverable shape.' 14 $mid 'Regular')
$c += (Box 'pr_grid' 'pr_i' 'Grid' @{ layout = 'horizontal'; gap = 16 })
$plats = @(
  'YouTube','TikTok','Threads','X','Facebook','Instagram'
)
$i = 0
foreach ($p in $plats) {
  $id = "pr_$i"
  $c += (Box $id 'pr_grid' $p @{
    layout = 'vertical'; gap = 10; padding = 16; width = 380; height = 220
    fill = $bg; stroke = $line; strokeWeight = 1; cornerRadius = 4
  })
  $c += (Rect "${id}_ph" $id 'thumb' 348 72 $fill)
  $c += (Txt "${id}_n" $id $p 16 $ink 'SemiBold')
  $c += (Txt "${id}_d" $id "Includes: PDF audit, growth recommendations, and supporting Excel data" 12 $mid 'Regular')
  $c += (Txt "${id}_price" $id 'Rp xxx.xxx' 14 $ink 'Medium')
  $c += (Box "${id}_acts" $id 'acts' @{ layout = 'horizontal'; gap = 8 })
  $c += (Btn "${id}_add" "${id}_acts" '[ Add to cart ]' $true)
  $c += (Btn "${id}_det" "${id}_acts" '[ Details ]' $false)
  $i++
}
$c += (Footer 'pr')

# ========== 03 PRODUCT DETAIL ==========
$c += (Frame 'pd' 'WF 03 Product detail' 4800 0)
$c += (SiteNav 'pd')
$c += (Box 'pd_i' 'pd' 'Inner' @{ layout = 'horizontal'; gap = 32; padding = 40; width = 1280 })
$c += (Box 'pd_left' 'pd_i' 'Left' @{ layout = 'vertical'; gap = 16; width = 720 })
$c += (Txt 'pd_ann' 'pd_left' '[ annotation: single SKU PDP — Social Audit Pro style whats included ]' 11 $mid 'Regular')
$c += (Txt 'pd_crumb' 'pd_left' 'Products  /  Instagram audit' 12 $mid 'Regular')
$c += (Txt 'pd_h' 'pd_left' 'Instagram audit' 32 $ink 'SemiBold')
$c += (Txt 'pd_desc' 'pd_left' 'See how your brand is doing on this platform and get practical steps to grow.' 14 $mid 'Regular')
$c += (Txt 'pd_list_h' 'pd_left' 'Whats included' 16 $ink 'SemiBold')
foreach ($item in @('Performance assessment', 'Audience feedback', 'Growth recommendations', 'PDF brand audit and supporting Excel data')) {
  $c += (Txt "pd_li_$($item.Substring(0,8))" 'pd_left' "- $item" 13 $ink 'Regular')
}
$c += (Box 'pd_buy' 'pd_i' 'Buy box' @{
  layout = 'vertical'; gap = 12; padding = 24; width = 400; height = 280
  fill = $soft; stroke = $line; strokeWeight = 1; cornerRadius = 4
})
$c += (Txt 'pd_price' 'pd_buy' 'Rp 149.000' 24 $ink 'SemiBold')
$c += (Txt 'pd_once' 'pd_buy' 'One-time · per profile' 12 $mid 'Regular')
$c += (Btn 'pd_add' 'pd_buy' '[ Add to cart ]' $true)
$c += (Btn 'pd_buy_now' 'pd_buy' '[ Buy now ]' $false)
$c += (Txt 'pd_note' 'pd_buy' 'Guest checkout available' 11 $mid 'Regular')
$c += (Footer 'pd')

# ========== 04 CART ==========
$c += (Frame 'ca' 'WF 04 Cart' 0 1300)
$c += (SiteNav 'ca')
$c += (Box 'ca_i' 'ca' 'Inner' @{ layout = 'horizontal'; gap = 32; padding = 40; width = 1280 })
$c += (Box 'ca_lines' 'ca_i' 'Lines' @{ layout = 'vertical'; gap = 12; width = 780 })
$c += (Txt 'ca_ann' 'ca_lines' '[ annotation: multi-SKU cart — editable qty remove, live total ]' 11 $mid 'Regular')
$c += (Txt 'ca_h' 'ca_lines' 'Cart' 28 $ink 'SemiBold')
foreach ($cartLine in @(
  @{ n = 'Instagram audit'; p = 'Rp 149.000' },
  @{ n = 'TikTok audit'; p = 'Rp 149.000' }
)) {
  $id = "ca_$($cartLine.n.Substring(0,4))"
  $c += (Box $id 'ca_lines' $cartLine.n @{
    layout = 'horizontal'; mainAlign = 'spaceBetween'; crossAlign = 'center'
    padding = 16; width = 760; fill = $bg; stroke = '#CCCCCC'; strokeWeight = 1; cornerRadius = 4
  })
  $c += (Box "${id}_meta" $id 'meta' @{ layout = 'vertical'; gap = 4 })
  $c += (Txt "${id}_n" "${id}_meta" $cartLine.n 15 $ink 'Medium')
  $c += (Txt "${id}_rm" "${id}_meta" '[ Remove ]' 12 $mid 'Regular')
  $c += (Txt "${id}_qty" $id 'Qty [ 1 ]' 13 $mid 'Regular')
  $c += (Txt "${id}_p" $id $cartLine.p 15 $ink 'Medium')
}
$c += (Box 'ca_sum' 'ca_i' 'Summary' @{
  layout = 'vertical'; gap = 12; padding = 24; width = 360; height = 260
  fill = $soft; stroke = $line; strokeWeight = 1; cornerRadius = 4
})
$c += (Txt 'ca_sh' 'ca_sum' 'Order summary' 16 $ink 'SemiBold')
$c += (Txt 'ca_sub' 'ca_sum' 'Subtotal     Rp 298.000' 13 $mid 'Regular')
$c += (Txt 'ca_tax' 'ca_sum' 'Tax                —' 13 $mid 'Regular')
$c += (Txt 'ca_tot' 'ca_sum' 'Total        Rp 298.000' 16 $ink 'SemiBold')
$c += (Btn 'ca_chk' 'ca_sum' '[ Checkout as guest ]' $true)
$c += (Btn 'ca_cont' 'ca_sum' '[ Continue shopping ]' $false)
$c += (Footer 'ca')

# ========== 05 EMPTY CART ==========
$c += (Frame 'ec' 'WF 05 Cart empty' 1600 1300)
$c += (SiteNav 'ec')
$c += (Box 'ec_i' 'ec' 'Inner' @{ layout = 'vertical'; gap = 16; padding = 80; width = 720 })
$c += (Txt 'ec_ann' 'ec_i' '[ annotation: empty state — invite to products ]' 11 $mid 'Regular')
$c += (Txt 'ec_h' 'ec_i' 'Your cart is empty' 28 $ink 'SemiBold')
$c += (Txt 'ec_p' 'ec_i' 'Add one or more platform audits to get started.' 14 $mid 'Regular')
$c += (Btn 'ec_cta' 'ec_i' '[ Browse products ]' $true)
$c += (Footer 'ec')

# ========== 06 GUEST CHECKOUT ==========
$c += (Frame 'ck' 'WF 06 Guest checkout' 3200 1300)
$c += (CheckoutNav 'ck')
$c += (Box 'ck_i' 'ck' 'Inner' @{ layout = 'horizontal'; gap = 40; padding = 40; width = 1280 })
$c += (Box 'ck_form' 'ck_i' 'Form' @{ layout = 'vertical'; gap = 14; width = 640 })
$c += (Txt 'ck_ann' 'ck_form' '[ annotation: Stripe-style focused checkout — minimal chrome, guest email ]' 11 $mid 'Regular')
$c += (Txt 'ck_h' 'ck_form' 'Guest checkout' 26 $ink 'SemiBold')
$c += (Txt 'ck_lab1' 'ck_form' 'Email (delivery + receipt)' 12 $mid 'Medium')
$c += (Box 'ck_email' 'ck_form' 'Email' @{
  layout = 'horizontal'; padding = 12; width = 560; height = 44; fill = $fill; stroke = $line; strokeWeight = 1; cornerRadius = 4
})
$c += (Txt 'ck_email_ph' 'ck_email' 'you@brand.com' 13 $mid 'Regular')
$c += (Txt 'ck_lab2' 'ck_form' 'Payment' 12 $mid 'Medium')
$c += (Rect 'ck_paybox' 'ck_form' 'Payment widget placeholder' 560 120 $fill)
$c += (Txt 'ck_payl' 'ck_form' '[ placeholder: card / payment provider widget ]' 11 $mid 'Regular')
$c += (Txt 'ck_note' 'ck_form' 'Account optional — Phase 2. You can create one later to see orders.' 12 $mid 'Regular')
$c += (Btn 'ck_pay' 'ck_form' '[ Pay now ]' $true)
$c += (Box 'ck_sum' 'ck_i' 'Summary' @{
  layout = 'vertical'; gap = 10; padding = 20; width = 400; height = 280
  fill = $soft; stroke = $line; strokeWeight = 1; cornerRadius = 4
})
$c += (Txt 'ck_sh' 'ck_sum' 'Order' 16 $ink 'SemiBold')
$c += (Txt 'ck_si' 'ck_sum' "Instagram audit  Rp 149.000`nTikTok audit       Rp 149.000`n`nTotal  Rp 298.000" 13 $mid 'Regular')
$c += (Txt 'ck_edit' 'ck_sum' '[ Edit cart ]' 12 $ink 'Medium')

# ========== 07 PAYMENT SUCCESS ==========
$c += (Frame 'ps' 'WF 07 Payment success' 4800 1300)
$c += (CheckoutNav 'ps')
$c += (Box 'ps_i' 'ps' 'Inner' @{ layout = 'vertical'; gap = 16; padding = 80; width = 720 })
$c += (Txt 'ps_ann' 'ps_i' '[ annotation: confirmation then configure purchase (New Relic post-purchase) ]' 11 $mid 'Regular')
$c += (Rect 'ps_check' 'ps_i' 'success mark' 48 48 $fill)
$c += (Txt 'ps_h' 'ps_i' 'Payment successful' 28 $ink 'SemiBold')
$c += (Txt 'ps_p' 'ps_i' 'Order #1042 · receipt sent to you@brand.com' 14 $mid 'Regular')
$c += (Txt 'ps_next' 'ps_i' 'Next step: enter public profile URLs for each platform.' 14 $ink 'Regular')
$c += (Btn 'ps_cta' 'ps_i' '[ Enter brand links ]' $true)

# ========== 08 ENTER LINKS ==========
$c += (Frame 'ln' 'WF 08 Enter brand links' 0 2600)
$c += (CheckoutNav 'ln')
$c += (Box 'ln_i' 'ln' 'Inner' @{ layout = 'vertical'; gap = 16; padding = 48; width = 800 })
$c += (Txt 'ln_ann' 'ln_i' '[ annotation: dynamic fields = purchased platforms only ]' 11 $mid 'Regular')
$c += (Txt 'ln_h' 'ln_i' 'Enter brand profile links' 26 $ink 'SemiBold')
$c += (Txt 'ln_p' 'ln_i' 'Public profile URLs. Private accounts cannot be audited.' 13 $mid 'Regular')
foreach ($f in @('Instagram', 'TikTok')) {
  $id = "ln_$f"
  $c += (Txt "${id}_lab" 'ln_i' "$f profile URL" 12 $mid 'Medium')
  $c += (Box $id 'ln_i' $f @{
    layout = 'horizontal'; padding = 12; width = 640; height = 44
    fill = $fill; stroke = $line; strokeWeight = 1; cornerRadius = 4
  })
  $c += (Txt "${id}_ph" $id "https://…" 13 $mid 'Regular')
}
$c += (Btn 'ln_go' 'ln_i' '[ Start audit ]' $true)

# ========== 09 PROGRESS ==========
$c += (Frame 'pg' 'WF 09 Audit progress' 1600 2600)
$c += (CheckoutNav 'pg')
$c += (Box 'pg_i' 'pg' 'Inner' @{ layout = 'vertical'; gap = 16; padding = 48; width = 800 })
$c += (Txt 'pg_ann' 'pg_i' '[ annotation: per-platform status list + overall progress ]' 11 $mid 'Regular')
$c += (Txt 'pg_h' 'pg_i' 'Audit in progress' 26 $ink 'SemiBold')
$c += (Box 'pg_bar_bg' 'pg_i' 'Progress track' @{ width = 640; height = 10; fill = $fill; cornerRadius = 4 })
$c += (Box 'pg_bar' 'pg_bar_bg' 'Fill' @{ width = 280; height = 10; fill = $ink; cornerRadius = 4 })
foreach ($st in @(
  @{ n = 'Instagram'; s = 'Review in progress' },
  @{ n = 'TikTok'; s = 'Queued' }
)) {
  $id = "pg_$($st.n)"
  $c += (Box $id 'pg_i' $st.n @{
    layout = 'horizontal'; mainAlign = 'spaceBetween'; padding = 14; width = 640
    fill = $bg; stroke = $line; strokeWeight = 1; cornerRadius = 4
  })
  $c += (Txt "${id}_n" $id $st.n 14 $ink 'Medium')
  $c += (Txt "${id}_s" $id $st.s 13 $mid 'Regular')
}
$c += (Txt 'pg_mail' 'pg_i' 'We email the PDF audit and supporting Excel data when the audit is ready.' 12 $mid 'Regular')

# ========== 10 RESULTS ==========
$c += (Frame 'rs' 'WF 10 Results' 3200 2600)
$c += (CheckoutNav 'rs')
$c += (Box 'rs_i' 'rs' 'Inner' @{ layout = 'vertical'; gap = 16; padding = 48; width = 800 })
$c += (Txt 'rs_ann' 'rs_i' '[ Future order archive. Phase 1 delivers both files by email. ]' 11 $mid 'Regular')
$c += (Txt 'rs_h' 'rs_i' 'Audit ready' 28 $ink 'SemiBold')
$c += (Txt 'rs_p' 'rs_i' 'Order #1042 · Instagram + TikTok' 14 $mid 'Regular')
$c += (Box 'rs_file' 'rs_i' 'File card' @{
  layout = 'horizontal'; mainAlign = 'spaceBetween'; crossAlign = 'center'
  padding = 16; width = 640; fill = $soft; stroke = $line; strokeWeight = 1; cornerRadius = 4
})
$c += (Txt 'rs_fn' 'rs_file' 'SnapBrand-1042.pdf · Findings and growth recommendations' 13 $ink 'Regular')
$c += (Btn 'rs_dl' 'rs_file' '[ Download report ]' $true)
$c += (Box 'rs_pdf' 'rs_i' 'Supporting data' @{
  layout = 'vertical'; gap = 8; padding = 16; width = 640
  fill = $fill; stroke = $line; strokeWeight = 1; cornerRadius = 4
})
$c += (Txt 'rs_pdfh' 'rs_pdf' 'Supporting Excel workbook' 14 $ink 'Medium')
$c += (Txt 'rs_pdfp' 'rs_pdf' 'The workbook contains supporting data for the audit.' 12 $mid 'Regular')
$c += (Btn 'rs_again' 'rs_i' '[ Audit another brand ]' $false)

# ========== 11 HOW IT WORKS ==========
$c += (Frame 'hw' 'WF 11 How it works' 4800 2600)
$c += (SiteNav 'hw')
$c += (Box 'hw_i' 'hw' 'Inner' @{ layout = 'vertical'; gap = 20; padding = 48; width = 900 })
$c += (Txt 'hw_h' 'hw_i' 'How it works' 28 $ink 'SemiBold')
$steps = @(
  '1 Choose platforms and add to cart',
  '2 Share your public profile links and email',
  '3 Pay as a guest',
  '4 We assess your social media performance',
  '5 Get your PDF audit and supporting Excel data by email'
)
foreach ($s in $steps) {
  $c += (Box "hw_$($s[0])" 'hw_i' $s @{
    layout = 'horizontal'; gap = 16; padding = 16; width = 800
    fill = $soft; stroke = $line; strokeWeight = 1; cornerRadius = 4
  })
  $c += (Rect "hw_$($s[0])_n" "hw_$($s[0])" 'num' 36 36 $fill)
  $c += (Txt "hw_$($s[0])_t" "hw_$($s[0])" $s 14 $ink 'Regular')
}
$c += (Btn 'hw_cta' 'hw_i' '[ Browse products ]' $true)
$c += (Footer 'hw')

# ========== 12 FAQ ==========
$c += (Frame 'fq' 'WF 12 FAQ' 0 3900)
$c += (SiteNav 'fq')
$c += (Box 'fq_i' 'fq' 'Inner' @{ layout = 'vertical'; gap = 16; padding = 48; width = 900 })
$c += (Txt 'fq_h' 'fq_i' 'FAQ' 28 $ink 'SemiBold')
$faqs = @(
  @{ q = 'Q: Do I need to log into the social accounts?'; a = 'A: No. Phase 1 uses public pages only.' },
  @{ q = 'Q: Why are some impressions estimated?'; a = 'A: Static Instagram posts often hide views. Methods are labeled in the sheet.' },
  @{ q = 'Q: What will I receive?'; a = 'A: A PDF audit with growth recommendations and supporting Excel data.' },
  @{ q = 'Q: Can I buy multiple platforms?'; a = 'A: Yes. Add each product to cart.' }
)
$fi = 0
foreach ($f in $faqs) {
  $c += (Box "fq_$fi" 'fq_i' "FAQ$fi" @{
    layout = 'vertical'; gap = 6; padding = 16; width = 800
    fill = $bg; stroke = $line; strokeWeight = 1; cornerRadius = 4
  })
  $c += (Txt "fq_${fi}q" "fq_$fi" $f.q 14 $ink 'SemiBold')
  $c += (Txt "fq_${fi}a" "fq_$fi" $f.a 13 $mid 'Regular')
  $fi++
}
$c += (Footer 'fq')

# ========== 13 SUPPORT ==========
$c += (Frame 'su' 'WF 13 Support' 1600 3900)
$c += (SiteNav 'su')
$c += (Box 'su_i' 'su' 'Inner' @{ layout = 'vertical'; gap = 14; padding = 48; width = 720 })
$c += (Txt 'su_h' 'su_i' 'Support' 28 $ink 'SemiBold')
$c += (Txt 'su_p' 'su_i' 'Include your order id if the audit failed or the file is missing.' 13 $mid 'Regular')
$c += (Txt 'su_l1' 'su_i' 'Order id (optional)' 12 $mid 'Medium')
$c += (Box 'su_ord' 'su_i' 'Order' @{ layout = 'horizontal'; padding = 12; width = 560; height = 44; fill = $fill; stroke = $line; strokeWeight = 1; cornerRadius = 4 })
$c += (Txt 'su_ord_ph' 'su_ord' '#1042' 13 $mid 'Regular')
$c += (Txt 'su_l2' 'su_i' 'Message' 12 $mid 'Medium')
$c += (Rect 'su_msg' 'su_i' 'Message area' 560 140 $fill)
$c += (Btn 'su_send' 'su_i' '[ Send message ]' $true)
$c += (Footer 'su')

# ========== 14–16 PHASE 2 ==========
foreach ($pair in @(
  @{ as = 'lg'; name = 'WF 14 Login Phase2'; x = 3200; y = 3900; title = 'Login'; fields = @('Email', 'Password') },
  @{ as = 'rg'; name = 'WF 15 Register Phase2'; x = 4800; y = 3900; title = 'Register'; fields = @('Name', 'Email', 'Password') }
)) {
  $c += (Frame $pair.as $pair.name $pair.x $pair.y)
  $c += (SiteNav $pair.as)
  $c += (Box "$($pair.as)_i" $pair.as 'Inner' @{ layout = 'vertical'; gap = 12; padding = 80; width = 480 })
  $c += (Txt "$($pair.as)_tag" "$($pair.as)_i" 'PHASE 2 STUB' 11 $mid 'SemiBold')
  $c += (Txt "$($pair.as)_h" "$($pair.as)_i" $pair.title 26 $ink 'SemiBold')
  $fi = 0
  foreach ($field in $pair.fields) {
    $c += (Txt "$($pair.as)_l$fi" "$($pair.as)_i" $field 12 $mid 'Medium')
    $c += (Box "$($pair.as)_f$fi" "$($pair.as)_i" $field @{
      layout = 'horizontal'; padding = 12; width = 360; height = 44
      fill = $fill; stroke = $line; strokeWeight = 1; cornerRadius = 4
    })
    $fi++
  }
  $c += (Btn "$($pair.as)_go" "$($pair.as)_i" "[ $($pair.title) ]" $true)
}

$c += (Frame 'ao' 'WF 16 Account orders Phase2' 0 5200)
$c += (SiteNav 'ao')
$c += (Box 'ao_i' 'ao' 'Inner' @{ layout = 'vertical'; gap = 14; padding = 48; width = 900 })
$c += (Txt 'ao_tag' 'ao_i' 'PHASE 2 STUB' 11 $mid 'SemiBold')
$c += (Txt 'ao_h' 'ao_i' 'Account · Orders' 26 $ink 'SemiBold')
foreach ($o in @('Order #1042 · IG + TikTok · Ready · [ Download ]', 'Order #1038 · YouTube · Ready · [ Download ]')) {
  $c += (Box "ao_$($o.Substring(7,4))" 'ao_i' $o @{
    layout = 'horizontal'; padding = 14; width = 800
    fill = $bg; stroke = $line; strokeWeight = 1; cornerRadius = 4
  })
  $c += (Txt "ao_$($o.Substring(7,4))_t" "ao_$($o.Substring(7,4))" $o 13 $ink 'Regular')
}

Write-Host "Commands: $($c.Count)"
$r = Batch 'Complete greyscale wireframes' $c 50
if ($r -match '"ok":true') { Write-Host 'BATCH_OK' } else { Write-Host $r; exit 1 }

$r2 = Exec 'file.save' @{ path = $path } 60
Write-Host $r2
