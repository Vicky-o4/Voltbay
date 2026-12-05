# =====================================================================
#  Voltbay - local electronics store + REST API
# ---------------------------------------------------------------------
#  Uses Windows PowerShell, which is built into Windows 10 and 11.
#  Nothing to install: no Node.js, no npm, no Python.
#
#  Start it:  double-click start-voltbay.bat (next to this file)
#  Store:     http://localhost:3000
#  API list:  http://localhost:3000/api
#
#  Hosting online: the included Dockerfile runs this same script on a
#  cloud host such as Render. When the host sets a PORT value, the store
#  listens on that port for every web address instead of localhost.
#  Optional settings on the host:
#    VOLTBAY_ADMIN_EMAIL, VOLTBAY_ADMIN_PASSWORD, VOLTBAY_ADMIN_NAME
#    -> creates that admin account on every start (useful when the
#       host wipes saved data on restart).
#
#  All data (products, accounts, carts, orders) is saved in
#  voltbay-data.json in this folder. Delete that file to start fresh.
#  The first account you create becomes the store admin.
# =====================================================================

$ErrorActionPreference = 'Stop'
try { Remove-TypeData System.Array -ErrorAction Stop } catch { }   # makes JSON arrays come out right in Windows PowerShell 5.1

# On your PC: http://localhost:3000. On a cloud host: the PORT it gives us, on every address.
$cloud    = [bool]$env:PORT
if ($cloud) { $port = [int]$env:PORT } else { $port = 3000 }
$sep      = [IO.Path]::DirectorySeparatorChar
$root     = [IO.Path]::GetFullPath($PSScriptRoot).TrimEnd($sep) + $sep
if ($cloud) { $prefix = "http://+:$port/" } else { $prefix = "http://localhost:$port/" }
$dataFile = Join-Path $root 'voltbay-data.json'
$utf8     = New-Object Text.UTF8Encoding($false)

# Starting catalog. To change products for a fresh store, edit this list,
# delete voltbay-data.json and restart. (Or use the admin product APIs.)
$seedProducts = @'
[
 {
  "id": "p001",
  "name": "Aurora X15 Pro",
  "category": "Laptops",
  "brand": "Nexa",
  "price": 1299.0,
  "emoji": "\ud83d\udcbb",
  "description": "15.6-inch OLED laptop with 32 GB RAM, 1 TB SSD and an RTX 4060 graphics card.",
  "rating": 4.7,
  "reviews": 49,
  "stock": 12,
  "specs": [
   "15.6\" 2.8K OLED, 120 Hz",
   "Intel Core i7-14700H",
   "32 GB DDR5 / 1 TB NVMe",
   "RTX 4060 8 GB"
  ]
 },
 {
  "id": "p002",
  "name": "Featherbook Air 13",
  "category": "Laptops",
  "brand": "Lumio",
  "price": 849.0,
  "emoji": "\ud83d\udcbb",
  "description": "Thin, fanless 13-inch laptop that weighs 1.1 kg and runs 18 hours on a charge.",
  "rating": 4.5,
  "reviews": 86,
  "stock": 20,
  "specs": [
   "13.3\" 2K IPS",
   "8-core ARM processor",
   "16 GB / 512 GB",
   "18 h battery"
  ]
 },
 {
  "id": "p003",
  "name": "Workhorse T14",
  "category": "Laptops",
  "brand": "Kestrel",
  "price": 1049.0,
  "emoji": "\ud83d\udcbb",
  "description": "Business laptop with a spill-resistant keyboard, fingerprint reader and plenty of ports.",
  "rating": 4.4,
  "reviews": 123,
  "stock": 8,
  "specs": [
   "14\" FHD anti-glare",
   "AMD Ryzen 7",
   "16 GB / 512 GB",
   "2\u00d7 USB-C, HDMI, Ethernet"
  ]
 },
 {
  "id": "p004",
  "name": "Pixelon 9",
  "category": "Smartphones",
  "brand": "Pixelon",
  "price": 799.0,
  "emoji": "\ud83d\udcf1",
  "description": "6.3-inch phone with a 50 MP main camera, 7 years of updates and all-day battery.",
  "rating": 4.6,
  "reviews": 160,
  "stock": 30,
  "specs": [
   "6.3\" 120 Hz OLED",
   "50 MP + 48 MP ultrawide",
   "128 GB",
   "4700 mAh"
  ]
 },
 {
  "id": "p005",
  "name": "Nova S24 Ultra",
  "category": "Smartphones",
  "brand": "Nova",
  "price": 1199.0,
  "emoji": "\ud83d\udcf1",
  "description": "Flagship phone with a built-in stylus and a 200 MP camera with 10\u00d7 zoom.",
  "rating": 4.8,
  "reviews": 197,
  "stock": 15,
  "specs": [
   "6.8\" QHD+ OLED",
   "200 MP main, 10\u00d7 telephoto",
   "256 GB",
   "Built-in stylus"
  ]
 },
 {
  "id": "p006",
  "name": "Budget One A5",
  "category": "Smartphones",
  "brand": "Lumio",
  "price": 199.0,
  "emoji": "\ud83d\udcf1",
  "description": "Affordable phone with a big screen and a two-day battery.",
  "rating": 4.1,
  "reviews": 234,
  "stock": 50,
  "specs": [
   "6.5\" HD+",
   "13 MP camera",
   "64 GB",
   "5000 mAh"
  ]
 },
 {
  "id": "p007",
  "name": "QuietWave 700",
  "category": "Headphones",
  "brand": "Sonix",
  "price": 349.0,
  "emoji": "\ud83c\udfa7",
  "description": "Over-ear noise-cancelling headphones with 30-hour battery and multipoint Bluetooth.",
  "rating": 4.7,
  "reviews": 271,
  "stock": 25,
  "specs": [
   "Active noise cancelling",
   "30 h battery",
   "Bluetooth 5.3",
   "USB-C fast charge"
  ]
 },
 {
  "id": "p008",
  "name": "Bassline Buds",
  "category": "Headphones",
  "brand": "Sonix",
  "price": 129.0,
  "emoji": "\ud83c\udfa7",
  "description": "True-wireless earbuds with deep bass, IPX5 sweat resistance and a pocket case.",
  "rating": 4.3,
  "reviews": 308,
  "stock": 60,
  "specs": [
   "IPX5",
   "8 h + 24 h case",
   "Touch controls",
   "Wireless charging"
  ]
 },
 {
  "id": "p009",
  "name": "Studio Monitor M50",
  "category": "Headphones",
  "brand": "Kestrel",
  "price": 169.0,
  "emoji": "\ud83c\udfa7",
  "description": "Wired studio headphones with flat, accurate sound for mixing and recording.",
  "rating": 4.6,
  "reviews": 345,
  "stock": 18,
  "specs": [
   "45 mm drivers",
   "Detachable cable",
   "Closed-back",
   "Folding design"
  ]
 },
 {
  "id": "p010",
  "name": "Orbit Watch 3",
  "category": "Wearables",
  "brand": "Nova",
  "price": 299.0,
  "emoji": "\u231a",
  "description": "Smartwatch with heart-rate, sleep tracking, GPS and contactless payments.",
  "rating": 4.4,
  "reviews": 382,
  "stock": 22,
  "specs": [
   "1.4\" AMOLED",
   "GPS + NFC",
   "5 ATM water resistant",
   "3-day battery"
  ]
 },
 {
  "id": "p011",
  "name": "Pulse Band Lite",
  "category": "Wearables",
  "brand": "Lumio",
  "price": 49.0,
  "emoji": "\u231a",
  "description": "Slim fitness band that tracks steps, sleep and heart rate for two weeks per charge.",
  "rating": 4.0,
  "reviews": 19,
  "stock": 80,
  "specs": [
   "0.96\" color screen",
   "14-day battery",
   "Heart-rate",
   "Sleep tracking"
  ]
 },
 {
  "id": "p012",
  "name": "Canvas Tab 11",
  "category": "Tablets",
  "brand": "Nova",
  "price": 549.0,
  "emoji": "\ud83d\udcf2",
  "description": "11-inch tablet with a 120 Hz screen, quad speakers and stylus support.",
  "rating": 4.5,
  "reviews": 56,
  "stock": 14,
  "specs": [
   "11\" 2.5K 120 Hz",
   "8 GB / 128 GB",
   "Quad speakers",
   "Stylus support"
  ]
 },
 {
  "id": "p013",
  "name": "Reader Glow",
  "category": "Tablets",
  "brand": "Kestrel",
  "price": 139.0,
  "emoji": "\ud83d\udcd6",
  "description": "E-ink reader with a warm front light, waterproofing and weeks of battery.",
  "rating": 4.6,
  "reviews": 93,
  "stock": 40,
  "specs": [
   "7\" 300 ppi E-ink",
   "Warm light",
   "IPX8",
   "6-week battery"
  ]
 },
 {
  "id": "p014",
  "name": "Lumio Vision 4K 55\"",
  "category": "TVs",
  "brand": "Lumio",
  "price": 649.0,
  "emoji": "\ud83d\udcfa",
  "description": "55-inch 4K smart TV with HDR10+, Dolby Atmos and a built-in streaming system.",
  "rating": 4.4,
  "reviews": 130,
  "stock": 9,
  "specs": [
   "55\" 4K LED",
   "HDR10+ / Dolby Vision",
   "3\u00d7 HDMI 2.1",
   "Smart TV OS"
  ]
 },
 {
  "id": "p015",
  "name": "Nexa OLED 65\"",
  "category": "TVs",
  "brand": "Nexa",
  "price": 1799.0,
  "emoji": "\ud83d\udcfa",
  "description": "65-inch OLED TV with perfect blacks and a 144 Hz gaming mode.",
  "rating": 4.8,
  "reviews": 167,
  "stock": 4,
  "specs": [
   "65\" 4K OLED",
   "144 Hz VRR",
   "4\u00d7 HDMI 2.1",
   "Dolby Atmos"
  ]
 },
 {
  "id": "p016",
  "name": "Snapline Z50",
  "category": "Cameras",
  "brand": "Pixelon",
  "price": 999.0,
  "emoji": "\ud83d\udcf7",
  "description": "Mirrorless camera with a 24 MP sensor, 4K60 video and in-body stabilisation.",
  "rating": 4.7,
  "reviews": 204,
  "stock": 7,
  "specs": [
   "24 MP APS-C",
   "4K 60 fps",
   "5-axis IBIS",
   "Weather sealed"
  ]
 },
 {
  "id": "p017",
  "name": "Action Cam Hero",
  "category": "Cameras",
  "brand": "Sonix",
  "price": 279.0,
  "emoji": "\ud83d\udcf7",
  "description": "Waterproof action camera that films 5K video and stays steady on bumpy rides.",
  "rating": 4.3,
  "reviews": 241,
  "stock": 16,
  "specs": [
   "5.3K 60 fps",
   "Waterproof to 10 m",
   "HyperSmooth stabilisation",
   "Front screen"
  ]
 },
 {
  "id": "p018",
  "name": "PlayCore 5",
  "category": "Gaming",
  "brand": "Nexa",
  "price": 499.0,
  "emoji": "\ud83c\udfae",
  "description": "Home games console with 4K graphics, fast SSD loading and a haptic controller.",
  "rating": 4.8,
  "reviews": 278,
  "stock": 10,
  "specs": [
   "4K 120 Hz",
   "1 TB SSD",
   "Haptic controller",
   "Ray tracing"
  ]
 },
 {
  "id": "p019",
  "name": "SwitchGo Handheld",
  "category": "Gaming",
  "brand": "Kestrel",
  "price": 349.0,
  "emoji": "\ud83d\udd79\ufe0f",
  "description": "Handheld console you can dock to your TV and play anywhere.",
  "rating": 4.6,
  "reviews": 315,
  "stock": 0,
  "specs": [
   "7\" OLED",
   "64 GB",
   "Dock included",
   "Detachable controllers"
  ]
 },
 {
  "id": "p020",
  "name": "Clicky Mech K2",
  "category": "Accessories",
  "brand": "Kestrel",
  "price": 89.0,
  "emoji": "\u2328\ufe0f",
  "description": "Wireless mechanical keyboard with hot-swappable switches and RGB lighting.",
  "rating": 4.5,
  "reviews": 352,
  "stock": 35,
  "specs": [
   "75% layout",
   "Hot-swap switches",
   "Bluetooth + USB-C",
   "RGB"
  ]
 },
 {
  "id": "p021",
  "name": "Glide Mouse Pro",
  "category": "Accessories",
  "brand": "Sonix",
  "price": 69.0,
  "emoji": "\ud83d\uddb1\ufe0f",
  "description": "Lightweight wireless mouse with a 26,000 DPI sensor and 70-hour battery.",
  "rating": 4.6,
  "reviews": 389,
  "stock": 45,
  "specs": [
   "63 g",
   "26K DPI",
   "70 h battery",
   "USB-C"
  ]
 },
 {
  "id": "p022",
  "name": "PowerBrick 20K",
  "category": "Accessories",
  "brand": "Lumio",
  "price": 45.0,
  "emoji": "\ud83d\udd0b",
  "description": "20,000 mAh power bank that charges a laptop and a phone at the same time.",
  "rating": 4.4,
  "reviews": 26,
  "stock": 70,
  "specs": [
   "20,000 mAh",
   "65 W USB-C PD",
   "2 ports",
   "LED charge display"
  ]
 },
 {
  "id": "p023",
  "name": "Boom Cube Speaker",
  "category": "Audio",
  "brand": "Sonix",
  "price": 119.0,
  "emoji": "\ud83d\udd0a",
  "description": "Portable Bluetooth speaker with 360\u00b0 sound and 20-hour battery.",
  "rating": 4.5,
  "reviews": 63,
  "stock": 28,
  "specs": [
   "360\u00b0 sound",
   "IP67",
   "20 h battery",
   "Pair two speakers"
  ]
 },
 {
  "id": "p024",
  "name": "Cinema Bar 5.1",
  "category": "Audio",
  "brand": "Nexa",
  "price": 399.0,
  "emoji": "\ud83d\udd0a",
  "description": "Soundbar with wireless subwoofer and Dolby Atmos for movie nights.",
  "rating": 4.4,
  "reviews": 100,
  "stock": 6,
  "specs": [
   "5.1 channels",
   "Wireless subwoofer",
   "Dolby Atmos",
   "HDMI eARC"
  ]
 }
]
'@

# ---------------------------------------------------------------------
#  Saving and loading data
# ---------------------------------------------------------------------
function New-List($items) {
    $list = New-Object 'System.Collections.Generic.List[object]'
    foreach ($i in $items) { if ($null -ne $i) { $list.Add($i) } }
    return ,$list
}

function Get-IsoNow { return (Get-Date).ToUniversalTime().ToString('o') }

function Read-Data {
    if (Test-Path -LiteralPath $dataFile) {
        try {
            $d = ConvertFrom-Json ([IO.File]::ReadAllText($dataFile, $utf8))
            return [pscustomobject]@{
                products = New-List $d.products
                users    = New-List $d.users
                sessions = New-List $d.sessions
                carts    = New-List $d.carts
                orders   = New-List $d.orders
            }
        } catch {
            Write-Host "  voltbay-data.json could not be read, so the store started fresh." -ForegroundColor Yellow
        }
    }
    return [pscustomobject]@{
        products = New-List (ConvertFrom-Json $seedProducts)
        users    = New-List @()
        sessions = New-List @()
        carts    = New-List @()
        orders   = New-List @()
    }
}

function Save-Data {
    $json = ConvertTo-Json -InputObject $script:data -Depth 12
    [IO.File]::WriteAllText($dataFile, $json, $utf8)
}

$script:data = Read-Data
Save-Data

# ---------------------------------------------------------------------
#  Helpers
# ---------------------------------------------------------------------
function Fail([int]$status, [string]$message) { throw "APIERR|$status|$message" }

function Get-Text($value, [int]$max = 200) {
    if ($null -eq $value) { return '' }
    $s = ([string]$value).Trim()
    if ($s.Length -gt $max) { $s = $s.Substring(0, $max) }
    return $s
}

function Round2([double]$n) { return [math]::Round($n, 2, [MidpointRounding]::AwayFromZero) }

function Get-Totals([double]$subtotal) {
    $s = Round2 $subtotal
    if ($s -eq 0 -or $s -ge 100) { $ship = 0 } else { $ship = 9.99 }
    $tax = Round2 ($s * 0.08)
    return @{ subtotal = $s; shipping = $ship; tax = $tax; total = (Round2 ($s + $ship + $tax)) }
}

function New-Token {
    $bytes = New-Object byte[] 32
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    return (($bytes | ForEach-Object { $_.ToString('x2') }) -join '')
}

function Get-PasswordHash([string]$password, [string]$salt) {
    $kdf = [Security.Cryptography.Rfc2898DeriveBytes]::new($password, [Convert]::FromBase64String($salt), 100000)
    return [Convert]::ToBase64String($kdf.GetBytes(32))
}

function Find-Product([string]$id) {
    foreach ($p in $script:data.products) { if ($p.id -eq $id) { return $p } }
    return $null
}
function Find-User([string]$id) {
    foreach ($u in $script:data.users) { if ($u.id -eq $id) { return $u } }
    return $null
}
function Find-Order([string]$id) {
    foreach ($o in $script:data.orders) { if ($o.id -eq $id) { return $o } }
    return $null
}

function Get-PublicUser($u) {
    return [ordered]@{ id = $u.id; name = $u.name; email = $u.email; role = $u.role; createdAt = $u.createdAt }
}

function Get-Token($req) {
    $auth = $req.Headers['Authorization']
    if ($auth -and $auth.StartsWith('Bearer ')) { return $auth.Substring(7).Trim() }
    $cookie = $req.Cookies['vb_session']
    if ($cookie) { return $cookie.Value }
    return $null
}

function Get-CurrentUser($req) {
    $token = Get-Token $req
    if (-not $token) { return $null }
    foreach ($s in $script:data.sessions) {
        if ($s.token -eq $token) { return (Find-User $s.userId) }
    }
    return $null
}
function Get-RequiredUser($req) {
    $u = Get-CurrentUser $req
    if (-not $u) { Fail 401 'Log in first. Use POST /api/auth/login, or log in on the store page.' }
    return $u
}
function Get-RequiredAdmin($req) {
    $u = Get-RequiredUser $req
    if ($u.role -ne 'admin') { Fail 403 'Only the store admin can use this. The first account created is the admin.' }
    return $u
}

function Read-Body($req) {
    if (-not $req.HasEntityBody) { return [pscustomobject]@{} }
    if ($req.ContentLength64 -gt 1MB) { Fail 413 'The request is too large.' }
    $reader = New-Object IO.StreamReader($req.InputStream, [Text.Encoding]::UTF8)
    $text = $reader.ReadToEnd()
    $reader.Close()
    if ([string]::IsNullOrWhiteSpace($text)) { return [pscustomobject]@{} }
    try { return (ConvertFrom-Json $text) } catch { Fail 400 'The request body must be valid JSON.' }
}

function Send-Json($res, [int]$status, $body, [string]$cookie = $null) {
    $json = ConvertTo-Json -InputObject $body -Depth 12 -Compress
    $bytes = $utf8.GetBytes($json)
    $res.StatusCode = $status
    $res.ContentType = 'application/json; charset=utf-8'
    $res.Headers['Cache-Control'] = 'no-store'
    if ($cookie) { $res.AppendHeader('Set-Cookie', $cookie) }
    $res.ContentLength64 = $bytes.Length
    $res.OutputStream.Write($bytes, 0, $bytes.Length)
}

function New-SessionCookie([string]$token) { return "vb_session=$token; Path=/; HttpOnly; SameSite=Strict" }

# ---------------------------------------------------------------------
#  Cart and order helpers
# ---------------------------------------------------------------------
function Get-CartRecord([string]$userId) {
    foreach ($c in $script:data.carts) { if ($c.userId -eq $userId) { return $c } }
    $c = [pscustomobject]@{ userId = $userId; items = @(); updatedAt = (Get-IsoNow) }
    $script:data.carts.Add($c)
    return $c
}

function Get-CartView($cart) {
    $lines = New-Object 'System.Collections.Generic.List[object]'
    $subtotal = 0.0
    $count = 0
    foreach ($it in @($cart.items)) {
        if ($null -eq $it) { continue }
        $p = Find-Product $it.productId
        if (-not $p) { continue }
        $lineTotal = Round2 ([double]$p.price * [int]$it.qty)
        $subtotal += $lineTotal
        $count += [int]$it.qty
        $lines.Add([ordered]@{
            productId = $p.id; name = $p.name; emoji = $p.emoji; brand = $p.brand; category = $p.category
            unitPrice = [double]$p.price; qty = [int]$it.qty; lineTotal = $lineTotal
            stockLeft = [int]$p.stock; addedAt = $it.addedAt
        })
    }
    $t = Get-Totals $subtotal
    return [ordered]@{
        userId = $cart.userId; items = $lines; itemCount = $count; distinctItems = $lines.Count
        subtotal = $t.subtotal; shipping = $t.shipping; tax = $t.tax; total = $t.total
        currency = 'USD'; updatedAt = $cart.updatedAt
    }
}

function Set-CartQty($cart, [string]$productId, [int]$qty, [bool]$add) {
    $p = Find-Product $productId
    if (-not $p) { Fail 404 "No product has the ID '$productId'." }
    if ($qty -lt 1) { Fail 400 'Quantity must be 1 or more.' }
    $existing = $null
    foreach ($it in @($cart.items)) { if ($it -and $it.productId -eq $productId) { $existing = $it } }
    $newQty = $qty
    if ($add -and $existing) { $newQty = [int]$existing.qty + $qty }
    if ([int]$p.stock -eq 0) { Fail 400 "$($p.name) is out of stock." }
    if ($newQty -gt [int]$p.stock) { Fail 400 "Only $($p.stock) of $($p.name) left in stock." }
    if ($existing) {
        $existing.qty = $newQty
    } else {
        if (-not $add) { Fail 404 "$($p.name) is not in the cart." }
        $cart.items = @(@($cart.items) + [pscustomobject]@{ productId = $p.id; qty = $newQty; addedAt = (Get-IsoNow) })
    }
    $cart.items = @(@($cart.items) | Where-Object { $null -ne $_ })
    $cart.updatedAt = Get-IsoNow
}

function Get-NextOrderId {
    $max = 1000
    foreach ($o in $script:data.orders) {
        if ($o.id -match '^VB-(\d+)$') { $n = [int]$Matches[1]; if ($n -gt $max) { $max = $n } }
    }
    return "VB-$($max + 1)"
}

$orderStatuses = @('Paid', 'Shipped', 'Delivered', 'Cancelled')

# ---------------------------------------------------------------------
#  The list of APIs (shown at GET /api and on the store's API page)
# ---------------------------------------------------------------------
function Get-BaseUrl($req) {
    # Behind a cloud host the public address is https; the host says so in X-Forwarded-Proto.
    $proto = $req.Headers['X-Forwarded-Proto']
    if ($proto) { $proto = ($proto -split ',')[0].Trim() } else { $proto = $req.Url.Scheme }
    $hostName = $req.Headers['X-Forwarded-Host']
    if (-not $hostName) { $hostName = $req.Headers['Host'] }
    if (-not $hostName) { $hostName = $req.Url.Authority }
    return "$($proto)://$(($hostName -split ',')[0].Trim())"
}

function Get-ApiIndex($req) {
    $e = {
        param($method, $path, $auth, $description, $body)
        $item = [ordered]@{ method = $method; path = $path; auth = $auth; description = $description }
        if ($body) { $item.body = $body }
        return $item
    }
    return [ordered]@{
        name    = 'Voltbay API'
        version = '1.0'
        baseUrl = "$(Get-BaseUrl $req)/api"
        auth    = 'Log in on the store page (your browser then sends a cookie), or call POST /api/auth/login and send the returned token as the header  Authorization: Bearer <token>'
        endpoints = @(
            (& $e 'GET'    '/api'                          'none'     'This list of APIs.' $null),
            (& $e 'GET'    '/api/products'                 'none'     'All products. Optional query: q, category, brand (comma-separated), minPrice, maxPrice, inStock=true, sort=price-asc|price-desc|rating|name' $null),
            (& $e 'GET'    '/api/products/{productId}'     'none'     'One product with price, stock and specs.' $null),
            (& $e 'GET'    '/api/categories'               'none'     'Categories with product counts.' $null),
            (& $e 'GET'    '/api/brands'                   'none'     'Brands with product counts.' $null),
            (& $e 'POST'   '/api/auth/register'            'none'     'Create an account. The first account becomes the admin.' '{ "name": "Asha Rao", "email": "asha@example.com", "password": "secret12" }'),
            (& $e 'POST'   '/api/auth/login'               'none'     'Log in. Returns a token.' '{ "email": "asha@example.com", "password": "secret12" }'),
            (& $e 'POST'   '/api/auth/logout'              'customer' 'Log out (ends this token).' $null),
            (& $e 'GET'    '/api/me'                       'customer' 'The logged-in account, its token, order count and total spent.' $null),
            (& $e 'GET'    '/api/cart'                     'customer' 'Your cart: each item with unit price, quantity and line total, plus subtotal, shipping, tax and total.' $null),
            (& $e 'POST'   '/api/cart/items'               'customer' 'Add a product to your cart (adds to the quantity if already there).' '{ "productId": "p001", "qty": 1 }'),
            (& $e 'PUT'    '/api/cart/items/{productId}'   'customer' 'Set the quantity of an item in your cart.' '{ "qty": 2 }'),
            (& $e 'DELETE' '/api/cart/items/{productId}'   'customer' 'Remove one item from your cart.' $null),
            (& $e 'DELETE' '/api/cart'                     'customer' 'Empty your cart.' $null),
            (& $e 'POST'   '/api/orders'                   'customer' 'Check out: turns your cart into an order. Test card 4242424242424242 pays; any card ending in 0000 is declined.' '{ "shipping": { "fullName": "Asha Rao", "address": "12 Marine Drive", "city": "Mumbai", "postalCode": "400020" }, "cardNumber": "4242424242424242" }'),
            (& $e 'GET'    '/api/orders'                   'customer' 'Your orders, newest first, with every item and price.' $null),
            (& $e 'GET'    '/api/orders/{orderId}'         'customer' 'One order by its ID, for example VB-1001.' $null),
            (& $e 'GET'    '/api/admin/stats'              'admin'    'Store totals: revenue, orders, items sold, average order, best sellers, sales by category, low stock.' $null),
            (& $e 'GET'    '/api/admin/orders'             'admin'    'Every order from every customer. Optional query: status=Paid|Shipped|Delivered|Cancelled' $null),
            (& $e 'PATCH'  '/api/admin/orders/{orderId}'   'admin'    'Change an order status: Paid, Shipped, Delivered or Cancelled (cancelling puts the stock back).' '{ "status": "Shipped" }'),
            (& $e 'GET'    '/api/admin/users'              'admin'    'Every account with its order count and total spent.' $null),
            (& $e 'GET'    '/api/admin/carts'              'admin'    'Every cart that has items in it right now.' $null),
            (& $e 'POST'   '/api/admin/products'           'admin'    'Add a product.' '{ "name": "Mini Speaker", "category": "Audio", "brand": "Sonix", "price": 39.99, "stock": 25, "emoji": "...", "description": "...", "specs": ["..."] }'),
            (& $e 'PUT'    '/api/admin/products/{productId}' 'admin'  'Change any of a product''s fields, such as price or stock.' '{ "price": 1199, "stock": 10 }'),
            (& $e 'DELETE' '/api/admin/products/{productId}' 'admin'  'Delete a product.' $null)
        )
    }
}

# ---------------------------------------------------------------------
#  API routes
# ---------------------------------------------------------------------
function Invoke-Api($req, $res) {
    $method = $req.HttpMethod.ToUpper()
    $path = $req.Url.AbsolutePath.TrimEnd('/')
    $route = "$method $path"
    $qs = $req.QueryString

    # ----- Catalog -----
    if ($route -eq 'GET /api') { Send-Json $res 200 (Get-ApiIndex $req); return }

    if ($route -eq 'GET /api/products') {
        $list = $script:data.products.ToArray()
        $q = Get-Text $qs['q']
        if ($q) {
            $ql = $q.ToLower()
            $list = @($list | Where-Object { ("$($_.name) $($_.brand) $($_.category) $($_.description)").ToLower().Contains($ql) })
        }
        $category = Get-Text $qs['category']
        if ($category) { $list = @($list | Where-Object { $_.category -eq $category }) }
        $brand = Get-Text $qs['brand']
        if ($brand) { $brands = @($brand.Split(',') | ForEach-Object { $_.Trim() }); $list = @($list | Where-Object { $brands -contains $_.brand }) }
        if ($qs['minPrice']) { $min = [double]$qs['minPrice']; $list = @($list | Where-Object { [double]$_.price -ge $min }) }
        if ($qs['maxPrice']) { $max = [double]$qs['maxPrice']; $list = @($list | Where-Object { [double]$_.price -le $max }) }
        if ($qs['inStock'] -eq 'true') { $list = @($list | Where-Object { [int]$_.stock -gt 0 }) }
        switch ($qs['sort']) {
            'price-asc'  { $list = @($list | Sort-Object -Property @{ Expression = { [double]$_.price } }) }
            'price-desc' { $list = @($list | Sort-Object -Property @{ Expression = { [double]$_.price } } -Descending) }
            'rating'     { $list = @($list | Sort-Object -Property @{ Expression = { [double]$_.rating } } -Descending) }
            'name'       { $list = @($list | Sort-Object -Property name) }
        }
        Send-Json $res 200 $list
        return
    }

    if ($path -match '^/api/products/([^/]+)$' -and $method -eq 'GET') {
        $p = Find-Product $Matches[1]
        if (-not $p) { Fail 404 "No product has the ID '$($Matches[1])'." }
        Send-Json $res 200 $p
        return
    }

    if ($route -eq 'GET /api/categories' -or $route -eq 'GET /api/brands') {
        $field = 'category'; if ($path -eq '/api/brands') { $field = 'brand' }
        $groups = @($script:data.products | Group-Object -Property $field | Sort-Object Name | ForEach-Object {
            [ordered]@{ name = $_.Name; productCount = $_.Count; inStockCount = @($_.Group | Where-Object { [int]$_.stock -gt 0 }).Count }
        })
        Send-Json $res 200 $groups
        return
    }

    # ----- Accounts -----
    if ($route -eq 'POST /api/auth/register') {
        $b = Read-Body $req
        $name = Get-Text $b.name 80
        $email = (Get-Text $b.email 120).ToLower()
        $password = [string]$b.password
        if (-not $name -or -not $email -or -not $password) { Fail 400 'Enter your name, email and a password.' }
        if ($email -notmatch '^[^\s@]+@[^\s@]+\.[^\s@]+$') { Fail 400 'Enter a valid email address.' }
        if ($password.Length -lt 6) { Fail 400 'Use a password with at least 6 characters.' }
        foreach ($u in $script:data.users) { if ($u.email -eq $email) { Fail 409 'An account with this email already exists. Log in instead.' } }
        $saltBytes = New-Object byte[] 16
        [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($saltBytes)
        $salt = [Convert]::ToBase64String($saltBytes)
        $role = 'customer'; if ($script:data.users.Count -eq 0) { $role = 'admin' }
        $user = [pscustomobject]@{
            id = [guid]::NewGuid().ToString(); name = $name; email = $email; role = $role
            salt = $salt; passwordHash = (Get-PasswordHash $password $salt); createdAt = (Get-IsoNow)
        }
        $script:data.users.Add($user)
        $token = New-Token
        $script:data.sessions.Add([pscustomobject]@{ token = $token; userId = $user.id; createdAt = (Get-IsoNow) })
        Save-Data
        Send-Json $res 201 ([ordered]@{ token = $token; user = (Get-PublicUser $user) }) (New-SessionCookie $token)
        return
    }

    if ($route -eq 'POST /api/auth/login') {
        $b = Read-Body $req
        $email = (Get-Text $b.email 120).ToLower()
        $user = $null
        foreach ($u in $script:data.users) { if ($u.email -eq $email) { $user = $u } }
        if (-not $user -or (Get-PasswordHash ([string]$b.password) $user.salt) -ne $user.passwordHash) {
            Fail 401 'Email or password is incorrect.'
        }
        $token = New-Token
        $script:data.sessions.Add([pscustomobject]@{ token = $token; userId = $user.id; createdAt = (Get-IsoNow) })
        Save-Data
        Send-Json $res 200 ([ordered]@{ token = $token; user = (Get-PublicUser $user) }) (New-SessionCookie $token)
        return
    }

    if ($route -eq 'POST /api/auth/logout') {
        $token = Get-Token $req
        if ($token) {
            $script:data.sessions = New-List @($script:data.sessions | Where-Object { $_.token -ne $token })
            Save-Data
        }
        Send-Json $res 200 ([ordered]@{ ok = $true }) 'vb_session=; Path=/; Max-Age=0; HttpOnly; SameSite=Strict'
        return
    }

    if ($route -eq 'GET /api/me') {
        $u = Get-RequiredUser $req
        $mine = @($script:data.orders | Where-Object { $_.userId -eq $u.id -and $_.status -ne 'Cancelled' })
        $spent = 0.0; foreach ($o in $mine) { $spent += [double]$o.total }
        $info = Get-PublicUser $u
        $info.token = Get-Token $req
        $info.orderCount = $mine.Count
        $info.totalSpent = Round2 $spent
        Send-Json $res 200 $info
        return
    }

    # ----- Cart -----
    if ($path -eq '/api/cart' -or $path -like '/api/cart/*') {
        $u = Get-RequiredUser $req
        $cart = Get-CartRecord $u.id
        if ($route -eq 'GET /api/cart') { Send-Json $res 200 (Get-CartView $cart); return }
        if ($route -eq 'DELETE /api/cart') {
            $cart.items = @(); $cart.updatedAt = Get-IsoNow; Save-Data
            Send-Json $res 200 (Get-CartView $cart); return
        }
        if ($route -eq 'POST /api/cart/items') {
            $b = Read-Body $req
            $qty = 1; if ($null -ne $b.qty) { $qty = [int]$b.qty }
            Set-CartQty $cart (Get-Text $b.productId 40) $qty $true
            Save-Data
            Send-Json $res 200 (Get-CartView $cart); return
        }
        if ($path -match '^/api/cart/items/([^/]+)$') {
            $productId = $Matches[1]
            if ($method -eq 'PUT') {
                $b = Read-Body $req
                Set-CartQty $cart $productId ([int]$b.qty) $false
                Save-Data
                Send-Json $res 200 (Get-CartView $cart); return
            }
            if ($method -eq 'DELETE') {
                $cart.items = @(@($cart.items) | Where-Object { $_ -and $_.productId -ne $productId })
                $cart.updatedAt = Get-IsoNow; Save-Data
                Send-Json $res 200 (Get-CartView $cart); return
            }
        }
    }

    # ----- Orders -----
    if ($route -eq 'POST /api/orders') {
        $u = Get-RequiredUser $req
        $cart = Get-CartRecord $u.id
        $view = Get-CartView $cart
        if ($view.items.Count -eq 0) { Fail 400 'Your cart is empty.' }
        $b = Read-Body $req
        $s = $b.shipping
        $address = [pscustomobject]@{
            fullName = (Get-Text $s.fullName); address = (Get-Text $s.address)
            city = (Get-Text $s.city 80); postalCode = (Get-Text $s.postalCode 20)
        }
        if (-not $address.fullName -or -not $address.address -or -not $address.city -or -not $address.postalCode) { Fail 400 'Fill in every shipping field.' }
        $card = ([string]$b.cardNumber) -replace '[\s-]', ''
        if ($card -notmatch '^\d{16}$') { Fail 400 'Card number must be 16 digits.' }
        if ($card.EndsWith('0000')) { Fail 402 'Payment declined (test card ending in 0000). Try another card.' }
        foreach ($line in $view.items) {
            $p = Find-Product $line.productId
            if ([int]$p.stock -lt $line.qty) { Fail 400 "Only $($p.stock) of $($p.name) left in stock. Lower the quantity and try again." }
        }
        $items = @()
        foreach ($line in $view.items) {
            $p = Find-Product $line.productId
            $p.stock = [int]$p.stock - $line.qty
            $items += [pscustomobject]@{
                productId = $line.productId; name = $line.name; emoji = $line.emoji; brand = $line.brand; category = $line.category
                unitPrice = $line.unitPrice; qty = $line.qty; lineTotal = $line.lineTotal
            }
        }
        $now = Get-IsoNow
        $order = [pscustomobject]@{
            id = (Get-NextOrderId); userId = $u.id; customerName = $u.name; customerEmail = $u.email
            items = $items; itemCount = $view.itemCount
            subtotal = $view.subtotal; shipping = $view.shipping; tax = $view.tax; total = $view.total; currency = 'USD'
            payment = [pscustomobject]@{ method = 'card'; cardLast4 = $card.Substring(12); status = 'Approved' }
            shippingAddress = $address
            status = 'Paid'; createdAt = $now; updatedAt = $now
        }
        $script:data.orders.Add($order)
        $cart.items = @(); $cart.updatedAt = $now
        Save-Data
        Send-Json $res 201 $order
        return
    }

    if ($route -eq 'GET /api/orders') {
        $u = Get-RequiredUser $req
        $mine = @($script:data.orders | Where-Object { $_.userId -eq $u.id } | Sort-Object -Property { [datetime]$_.createdAt } -Descending)
        Send-Json $res 200 $mine
        return
    }

    if ($path -match '^/api/orders/([^/]+)$' -and $method -eq 'GET') {
        $u = Get-RequiredUser $req
        $o = Find-Order $Matches[1]
        if (-not $o -or ($o.userId -ne $u.id -and $u.role -ne 'admin')) { Fail 404 "No order with the ID '$($Matches[1])' was found in your account." }
        Send-Json $res 200 $o
        return
    }

    # ----- Admin -----
    if ($path -like '/api/admin/*') {
        $null = Get-RequiredAdmin $req

        if ($route -eq 'GET /api/admin/stats') {
            $active = @($script:data.orders | Where-Object { $_.status -ne 'Cancelled' })
            $revenue = 0.0; $itemsSold = 0
            $byProduct = @{}; $byCategory = @{}
            foreach ($o in $active) {
                $revenue += [double]$o.total
                foreach ($i in @($o.items)) {
                    $itemsSold += [int]$i.qty
                    if (-not $byProduct.ContainsKey($i.productId)) { $byProduct[$i.productId] = [ordered]@{ productId = $i.productId; name = $i.name; qtySold = 0; revenue = 0.0 } }
                    $byProduct[$i.productId].qtySold += [int]$i.qty
                    $byProduct[$i.productId].revenue = Round2 ($byProduct[$i.productId].revenue + [double]$i.lineTotal)
                    $cat = [string]$i.category
                    if (-not $byCategory.ContainsKey($cat)) { $byCategory[$cat] = [ordered]@{ category = $cat; qtySold = 0; revenue = 0.0 } }
                    $byCategory[$cat].qtySold += [int]$i.qty
                    $byCategory[$cat].revenue = Round2 ($byCategory[$cat].revenue + [double]$i.lineTotal)
                }
            }
            $statusCounts = [ordered]@{}
            foreach ($st in $orderStatuses) { $statusCounts[$st] = @($script:data.orders | Where-Object { $_.status -eq $st }).Count }
            $avg = 0; if ($active.Count -gt 0) { $avg = Round2 ($revenue / $active.Count) }
            Send-Json $res 200 ([ordered]@{
                revenue = (Round2 $revenue); currency = 'USD'
                orderCount = $script:data.orders.Count; activeOrderCount = $active.Count; averageOrderValue = $avg
                itemsSold = $itemsSold; customerCount = $script:data.users.Count; productCount = $script:data.products.Count
                ordersByStatus = $statusCounts
                bestSellers = @($byProduct.Values | Sort-Object -Property { $_.qtySold } -Descending | Select-Object -First 5)
                salesByCategory = @($byCategory.Values | Sort-Object -Property { $_.revenue } -Descending)
                lowStock = @($script:data.products | Where-Object { [int]$_.stock -le 5 } | ForEach-Object { [ordered]@{ productId = $_.id; name = $_.name; stock = [int]$_.stock } })
                openCarts = @($script:data.carts | Where-Object { @($_.items).Count -gt 0 }).Count
            })
            return
        }

        if ($route -eq 'GET /api/admin/orders') {
            $list = $script:data.orders.ToArray()
            if ($qs['status']) { $st = $qs['status']; $list = @($list | Where-Object { $_.status -eq $st }) }
            Send-Json $res 200 @($list | Sort-Object -Property { [datetime]$_.createdAt } -Descending)
            return
        }

        if ($path -match '^/api/admin/orders/([^/]+)$' -and $method -eq 'PATCH') {
            $o = Find-Order $Matches[1]
            if (-not $o) { Fail 404 "No order has the ID '$($Matches[1])'." }
            $b = Read-Body $req
            $new = Get-Text $b.status 20
            $match = $orderStatuses | Where-Object { $_ -eq $new }
            if (-not $match) { Fail 400 'Status must be Paid, Shipped, Delivered or Cancelled.' }
            if ($o.status -eq 'Cancelled' -and $match -ne 'Cancelled') { Fail 400 'A cancelled order cannot be reopened.' }
            if ($match -eq 'Cancelled' -and $o.status -ne 'Cancelled') {
                foreach ($i in @($o.items)) { $p = Find-Product $i.productId; if ($p) { $p.stock = [int]$p.stock + [int]$i.qty } }
            }
            $o.status = $match
            $o.updatedAt = Get-IsoNow
            Save-Data
            Send-Json $res 200 $o
            return
        }

        if ($route -eq 'GET /api/admin/users') {
            $list = @($script:data.users | ForEach-Object {
                $usr = $_
                $uid = $usr.id
                $mine = @($script:data.orders | Where-Object { $_.userId -eq $uid -and $_.status -ne 'Cancelled' })
                $spent = 0.0; foreach ($o in $mine) { $spent += [double]$o.total }
                $info = Get-PublicUser $usr
                $info.orderCount = $mine.Count
                $info.totalSpent = Round2 $spent
                $info
            })
            Send-Json $res 200 $list
            return
        }

        if ($route -eq 'GET /api/admin/carts') {
            $list = @($script:data.carts | Where-Object { @($_.items).Count -gt 0 } | ForEach-Object {
                $c = $_
                $view = Get-CartView $c
                $owner = Find-User $c.userId
                if ($owner) { $view.customerName = $owner.name; $view.customerEmail = $owner.email }
                $view
            })
            Send-Json $res 200 $list
            return
        }

        if ($route -eq 'POST /api/admin/products') {
            $b = Read-Body $req
            $name = Get-Text $b.name 120; $category = Get-Text $b.category 60; $brand = Get-Text $b.brand 60
            if (-not $name -or -not $category -or -not $brand -or $null -eq $b.price) { Fail 400 'A product needs name, category, brand and price.' }
            if ([double]$b.price -lt 0) { Fail 400 'Price cannot be negative.' }
            $max = 0
            foreach ($p in $script:data.products) { if ($p.id -match '^p(\d+)$') { $n = [int]$Matches[1]; if ($n -gt $max) { $max = $n } } }
            $emoji = Get-Text $b.emoji 8; if (-not $emoji) { $emoji = [char]::ConvertFromUtf32(0x1F50C) }
            $stock = 0; if ($null -ne $b.stock) { $stock = [int]$b.stock }
            $specs = @(); if ($b.specs) { $specs = @($b.specs | ForEach-Object { Get-Text $_ 120 }) }
            $product = [pscustomobject]@{
                id = ('p{0:D3}' -f ($max + 1)); name = $name; category = $category; brand = $brand
                price = (Round2 ([double]$b.price)); emoji = $emoji; description = (Get-Text $b.description 500)
                rating = 0; reviews = 0; stock = $stock; specs = $specs
            }
            $script:data.products.Add($product)
            Save-Data
            Send-Json $res 201 $product
            return
        }

        if ($path -match '^/api/admin/products/([^/]+)$') {
            $p = Find-Product $Matches[1]
            if (-not $p) { Fail 404 "No product has the ID '$($Matches[1])'." }
            if ($method -eq 'PUT' -or $method -eq 'PATCH') {
                $b = Read-Body $req
                if ($null -ne $b.name)        { $p.name = Get-Text $b.name 120 }
                if ($null -ne $b.category)    { $p.category = Get-Text $b.category 60 }
                if ($null -ne $b.brand)       { $p.brand = Get-Text $b.brand 60 }
                if ($null -ne $b.price)       { if ([double]$b.price -lt 0) { Fail 400 'Price cannot be negative.' }; $p.price = Round2 ([double]$b.price) }
                if ($null -ne $b.stock)       { if ([int]$b.stock -lt 0) { Fail 400 'Stock cannot be negative.' }; $p.stock = [int]$b.stock }
                if ($null -ne $b.emoji)       { $p.emoji = Get-Text $b.emoji 8 }
                if ($null -ne $b.description) { $p.description = Get-Text $b.description 500 }
                if ($null -ne $b.specs)       { $p.specs = @($b.specs | ForEach-Object { Get-Text $_ 120 }) }
                Save-Data
                Send-Json $res 200 $p
                return
            }
            if ($method -eq 'DELETE') {
                $script:data.products = New-List @($script:data.products | Where-Object { $_.id -ne $p.id })
                foreach ($c in $script:data.carts) { $c.items = @(@($c.items) | Where-Object { $_ -and $_.productId -ne $p.id }) }
                Save-Data
                Send-Json $res 200 ([ordered]@{ deleted = $p.id })
                return
            }
        }
    }

    Fail 404 "There is no API at $method $path. See GET /api for the full list."
}

# ---------------------------------------------------------------------
#  Optional ready-made admin account (set on the host, see top of file)
# ---------------------------------------------------------------------
if ($env:VOLTBAY_ADMIN_EMAIL -and $env:VOLTBAY_ADMIN_PASSWORD) {
    $adminEmail = ([string]$env:VOLTBAY_ADMIN_EMAIL).Trim().ToLower()
    $adminExists = $false
    foreach ($u in $script:data.users) { if ($u.email -eq $adminEmail) { $adminExists = $true } }
    if (-not $adminExists) {
        $saltBytes = New-Object byte[] 16
        [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($saltBytes)
        $adminSalt = [Convert]::ToBase64String($saltBytes)
        $adminName = 'Store Admin'
        if ($env:VOLTBAY_ADMIN_NAME) { $adminName = Get-Text $env:VOLTBAY_ADMIN_NAME 80 }
        $script:data.users.Insert(0, [pscustomobject]@{
            id = [guid]::NewGuid().ToString(); name = $adminName; email = $adminEmail; role = 'admin'
            salt = $adminSalt; passwordHash = (Get-PasswordHash ([string]$env:VOLTBAY_ADMIN_PASSWORD) $adminSalt); createdAt = (Get-IsoNow)
        })
        Save-Data
        Write-Host "  Created admin account $adminEmail"
    }
}

# ---------------------------------------------------------------------
#  Web server
# ---------------------------------------------------------------------
if (-not (Test-Path -LiteralPath (Join-Path $root 'index.html'))) {
    Write-Host ""
    Write-Host "  index.html is missing. Put index.html in the same folder as serve.ps1." -ForegroundColor Yellow
    exit 1
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)
try {
    $listener.Start()
} catch {
    Write-Host ""
    Write-Host "  The store couldn't start on port $port." -ForegroundColor Yellow
    Write-Host "  It may already be running in another window. Close that window and try again."
    exit 1
}

# Only these kinds of files are served. voltbay-data.json, serve.ps1 and other files stay private.
$types = @{
    '.html' = 'text/html; charset=utf-8'; '.css' = 'text/css; charset=utf-8'; '.js' = 'text/javascript; charset=utf-8'
    '.png' = 'image/png'; '.jpg' = 'image/jpeg'; '.jpeg' = 'image/jpeg'; '.gif' = 'image/gif'
    '.webp' = 'image/webp'; '.svg' = 'image/svg+xml'; '.ico' = 'image/x-icon'
}

Write-Host ""
Write-Host "  Voltbay is running!" -ForegroundColor Green
if ($cloud) {
    Write-Host "  Listening on port $port (cloud mode). Open the address your host gives you."
} else {
    Write-Host "  Store:     $prefix"
    Write-Host "  API list:  $($prefix)api"
    Write-Host "  Keep this window open while you use the store. Close it to stop."
}
Write-Host "  Data file: $dataFile"
Write-Host ""
if (-not $cloud -and -not $env:VOLTBAY_NO_BROWSER) { try { Start-Process $prefix } catch { } }

try {
    while ($listener.IsListening) {
        $task = $listener.GetContextAsync()
        while (-not $task.AsyncWaitHandle.WaitOne(300)) { }
        $context  = $task.GetAwaiter().GetResult()
        $request  = $context.Request
        $response = $context.Response
        try {
            $urlPath = $request.Url.AbsolutePath
            if ($urlPath -eq '/api' -or $urlPath.StartsWith('/api/')) {
                try {
                    Invoke-Api $request $response
                } catch {
                    $msg = $_.Exception.Message
                    if ($msg.StartsWith('APIERR|')) {
                        $parts = $msg.Split('|', 3)
                        Send-Json $response ([int]$parts[1]) ([ordered]@{ error = $parts[2] })
                    } else {
                        Write-Host "  Error: $msg" -ForegroundColor Red
                        Send-Json $response 500 ([ordered]@{ error = 'The server hit an error. Check the Voltbay window for details.' })
                    }
                }
                Write-Host ("  {0} {1} -> {2}" -f $request.HttpMethod, $urlPath, $response.StatusCode)
            } else {
                $relative = [Uri]::UnescapeDataString($urlPath).TrimStart('/').Replace('/', $sep)
                if ($relative -eq '') { $relative = 'index.html' }
                $fullPath = [IO.Path]::GetFullPath((Join-Path $root $relative))
                $ext = [IO.Path]::GetExtension($fullPath).ToLower()
                if ($fullPath.StartsWith($root, [StringComparison]::OrdinalIgnoreCase) -and $types.ContainsKey($ext) -and (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
                    $response.ContentType = $types[$ext]
                    $bytes = [IO.File]::ReadAllBytes($fullPath)
                } else {
                    $response.StatusCode  = 404
                    $response.ContentType = 'text/plain; charset=utf-8'
                    $bytes = $utf8.GetBytes("Not found. Go to the store's home page: /")
                }
                $response.Headers['Cache-Control'] = 'no-store'
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            }
        } catch {
            try { $response.StatusCode = 500 } catch { }
        } finally {
            try { $response.OutputStream.Close() } catch { }
        }
    }
} finally {
    $listener.Stop()
    $listener.Close()
}
