$ErrorActionPreference = 'Stop'

# Fail instead of reporting a successful install that did nothing
if ([System.Environment]::OSVersion.Version -lt [version]'10.0') {
  throw 'Thunderbird Daily requires Windows 10 or newer.'
}

# One nightly build, in its immutable dated folders ("latest" is overwritten every day)
$version = '164.0a1'
$baseUrl = 'https://ftp.mozilla.org/pub/thunderbird/nightly/2026/12'
$build   = '2026-12-11-11-04-34'

# Package parameters: /Language:es-MX  /Arch:win32
$pp   = Get-PackageParameters
$arch = if ($pp['Arch']) {
          # Mozilla's names (win64, win32 and the old win) plus the usual aliases (x64, amd64, 64, x86, 32)
          switch -regex ($pp['Arch']) {
            '^(win)?(32|x86|i?386)$|^win$'  { 'win32'; break }
            '^(win)?(64|x64|amd64|x86_64)$' { 'win64'; break }
            default { throw "Invalid /Arch '$($pp['Arch'])'. Use win64 or win32." }
          }
        }
        elseif ((Get-OSArchitectureWidth -Compare 64) -and $env:chocolateyForceX86 -ne 'true') { 'win64' }
        else { 'win32' }

# Languages of the installers of this build, from Mozilla's manifests (block written by update.ps1)
# <languages>
$languages = @{
  win32 = @(
    'af', 'ar', 'ast', 'be', 'bg', 'br', 'ca', 'cak', 'cs', 'cy', 'da', 'de',
    'dsb', 'el', 'en-CA', 'en-GB', 'en-US', 'es-AR', 'es-ES', 'es-MX', 'et', 'eu', 'fi', 'fr',
    'fy-NL', 'ga-IE', 'gd', 'gl', 'he', 'hr', 'hsb', 'hu', 'hy-AM', 'id', 'is', 'it',
    'ja', 'ka', 'kab', 'kk', 'ko', 'lt', 'lv', 'mk', 'ms', 'nb-NO', 'nl', 'nn-NO',
    'pa-IN', 'pl', 'pt-BR', 'pt-PT', 'rm', 'ro', 'ru', 'sk', 'sl', 'sq', 'sr', 'sv-SE',
    'th', 'tr', 'uk', 'uz', 'vi', 'zh-CN', 'zh-TW'
  )
  win64 = @(
    'af', 'ar', 'ast', 'be', 'bg', 'br', 'ca', 'cak', 'cs', 'cy', 'da', 'de',
    'dsb', 'el', 'en-CA', 'en-GB', 'en-US', 'es-AR', 'es-ES', 'es-MX', 'et', 'eu', 'fi', 'fr',
    'fy-NL', 'ga-IE', 'gd', 'gl', 'he', 'hr', 'hsb', 'hu', 'hy-AM', 'id', 'is', 'it',
    'ja', 'ka', 'kab', 'kk', 'ko', 'lt', 'lv', 'mk', 'ms', 'nb-NO', 'nl', 'nn-NO',
    'pa-IN', 'pl', 'pt-BR', 'pt-PT', 'rm', 'ro', 'ru', 'sk', 'sl', 'sq', 'sr', 'sv-SE',
    'th', 'tr', 'uk', 'uz', 'vi', 'zh-CN', 'zh-TW'
  )
}
# </languages>

# Preferred language: /Language, then the Windows display and regional languages, then en-US.
# Mozilla uses both full tags (es-MX, pt-BR) and bare languages (de, fr, ja), so for each tag try
# the exact tag, its base language and any variant of that language.
$requested = @($pp['Language'], (Get-UICulture).Name, (Get-Culture).Name, 'en-US') | Where-Object { $_ }
$available = @($languages[$arch])
$language  = $null
foreach ($tag in $requested) {
  $base = $tag.Split('-')[0]
  $language = @($available | Where-Object { $_ -eq $tag }) + @($available | Where-Object { $_ -eq $base }) +
              @($available | Where-Object { $_ -like "$base-*" }) | Select-Object -First 1
  if ($language) { break }
}
if (-not $language) { throw "No Thunderbird Daily $version installer found for architecture '$arch'." }
# Also warn when an explicit /Language gets a variant (es-CO -> es-AR); the automatic choice stays quiet
if ($language.Split('-')[0] -ne $requested[0].Split('-')[0] -or ($pp['Language'] -and $language -ne $pp['Language'])) {
  Write-Warning "Language '$($requested[0])' is not available for Thunderbird Daily $version; installing '$language'."
}

# sha256 of that installer, from the same manifests (block written by update.ps1). Every checksum is a
# literal: Chocolatey's package validator (rule CPMR0073) rejects a download whose checksum it cannot read here.
# <checksums>
switch ("$arch/$language") {
  'win32/af'    { $checksum = 'f19f50b1a8caf49ab009ff5cd616b49d382b1302e252484e91a4615b1baca000' }
  'win32/ar'    { $checksum = 'e4e2ba2d48196f4975c037fa9de495f569aaaf0a8a52399e4ec0de703fae0382' }
  'win32/ast'   { $checksum = '7a2a95300e95fc7585bfeb423337fe9d3157fe431ed80c25cd59c7af4f0a8fa5' }
  'win32/be'    { $checksum = '91eca99d8f00e0ffe21ae3cd21bdf5df9a48a620179c2e4dfbb02dfb0bebe58e' }
  'win32/bg'    { $checksum = 'ddc6ceede8da717da5acfb85febbf431d5cca80020656406a483eb501ae3cfef' }
  'win32/br'    { $checksum = '05bf0d1f0146ee5c557fb6048646ddf4724d614f20dbb814f211d5aa1512abc6' }
  'win32/ca'    { $checksum = 'ebf5b8032a4e550606a06d4049d23a0d961661fe4b8670318f54ee41fece378e' }
  'win32/cak'   { $checksum = 'bf1d97492f7ea69831c82fc339a0cb65325548a080e6c454a63caf50c2acb386' }
  'win32/cs'    { $checksum = '4f2e0324d679e56a8601c8771f9cece7313907b98d01e1ac4915dbf3b1a0989f' }
  'win32/cy'    { $checksum = '6370f54ae99f4f6700fcb77651b598ec7760662f4dd3d61f29424393bcb4b136' }
  'win32/da'    { $checksum = 'd524791a680fd5875a613acc05bfec81a3ddcaa4f8053e7dde81349b9b98d27e' }
  'win32/de'    { $checksum = '357b0f9952079ea483148a31ccd8b6e33a3cf098a75960b7ea1dbfbaf093eb2f' }
  'win32/dsb'   { $checksum = '844230d02c4f161535aa1d96daab4250a5d3bd40b41eb18a0b3078ac89d63b9f' }
  'win32/el'    { $checksum = '72a436836b618d7d2257672a5a77e4d1b1abfab0b6d28700a09b52bc16fe3f86' }
  'win32/en-CA' { $checksum = 'fe33fae9deef9dad16d9f08088c152db8c28a50d5f06df71f3e8020809a75144' }
  'win32/en-GB' { $checksum = '2cc9402a63145d96796da5263a0414a4e11de4bf0ceaba9b6fa55cc1f6d4bdd2' }
  'win32/en-US' { $checksum = '0eba61c4bbb753b40f0d994cb582a93f05fb3ee6c19ec1842d54329ae41cf3eb' }
  'win32/es-AR' { $checksum = '640bc110c0382359e4afd0611c2801038f80579f6d74546cb5a516fa53f4b40b' }
  'win32/es-ES' { $checksum = 'f0ae3eea3890116286718cde854c1a3fb9f5bd52dca9ae00151ecee12791aef2' }
  'win32/es-MX' { $checksum = '59b3ef5a4705db476f19b1653f7e57f73135b85e1f23c66fbef8ba705052bc5c' }
  'win32/et'    { $checksum = '9917372578488aa6689957507818e71a20ffb5f5209e181b77d402bb3adc2b7f' }
  'win32/eu'    { $checksum = 'd04d31e2659301758873599964052df1259a36a7531ba085e38a7c78534f127c' }
  'win32/fi'    { $checksum = 'd54c92ea3be44cf38a871ec0533f74eaa0632b51dff826ef84e6c45fa1f01ac1' }
  'win32/fr'    { $checksum = '559634c655785b2d4ff1f16a49affecdd23152d80d48d279a5ce39fa0cd6ff0c' }
  'win32/fy-NL' { $checksum = 'c9803963afc8f9ae85782a0572703a14074420b0ad7d52f09e3bc28b7e566b3a' }
  'win32/ga-IE' { $checksum = 'a3c6c4fc244b662c293739cb50183964ee56493cd4695341ba993639ccfcb38a' }
  'win32/gd'    { $checksum = 'f5fe7eeace4909d5aa71083f4947fa5a2289a378cdd47138b2811cfe4f7055fc' }
  'win32/gl'    { $checksum = 'fc4d330593a46a96f0cf1471bdac777db89d6095a6fd28138703603d263951a6' }
  'win32/he'    { $checksum = 'e4a99186f767025f35145729e251d83b62b01ac141c9e6233078de22de4d64f7' }
  'win32/hr'    { $checksum = '5c33b161fc5487bd3d091d3088b24686fa245fe13f0a98468af5cad68b53f118' }
  'win32/hsb'   { $checksum = '46782b7be7692cdc45780b58921103bba367873b97777986db914b121bec8e8b' }
  'win32/hu'    { $checksum = '35b17d0434898efff3d369e94e85cbf7f13b92375208d8ce568b0ff89c34307b' }
  'win32/hy-AM' { $checksum = '132605e7872858182bfafa1ef349f883f545101a48a448d59d852502ba5d1e3e' }
  'win32/id'    { $checksum = '49e0ff8f4f916dba25d5206bf6f5e171f5a5ee4fa049f104de1a3cd6bb6decbd' }
  'win32/is'    { $checksum = 'c2c181b3314c161cbe9e2ce2bffb4079b0ed6d5166332341d0892411f895bc2c' }
  'win32/it'    { $checksum = 'a8de11ac91fae06ffc4fa88c9846927aef7a909906dd5ac3b33383d743276d5b' }
  'win32/ja'    { $checksum = 'b5ac1b5e88cf84d941559ec4db30f1113c10b192661a770e2541e1219af50c82' }
  'win32/ka'    { $checksum = 'b6032d520f52ebff3569c677929fb25e07e09f7c88da737798d2df529a89b883' }
  'win32/kab'   { $checksum = '8e0e18c71e6fac53285c17bc88c59f8d82e8bda10b2b1afe8f1ce691400b8614' }
  'win32/kk'    { $checksum = '7f1cc9c1b47e4477a764cca05fa9d453b74556dd47b182412779df68b18700e8' }
  'win32/ko'    { $checksum = '845e94f9816b309f1a9b76d01d28a52dde96d2fc2a47dd9f161ea36132bfb768' }
  'win32/lt'    { $checksum = '3dc3684d2c13281f031e9afb5bf2fa039a70cd4b1636d6f9f57cb501cedc2b5e' }
  'win32/lv'    { $checksum = '6bb11c20b10960ba0525f7f87c563cc3c657d49c7b8136fc1ff07e70ae221573' }
  'win32/mk'    { $checksum = 'fe9454212ba8b468626a516b4e4126aa20cc6856a181d13355ee30f2ae51080e' }
  'win32/ms'    { $checksum = 'c05200991a7397193c8f5d63795c2e13d4f4577dde366300174316ae60e2fec7' }
  'win32/nb-NO' { $checksum = 'ae035539127736e27e445746f8f82605e9a1a7fc56129749c255ce1dc9e9af95' }
  'win32/nl'    { $checksum = '8b4610fef155176a876013c0262eb0afb3e94155b3f4201996d8be2a076a6945' }
  'win32/nn-NO' { $checksum = '8a4632b354243277ede610864a1af61ec68001a52cb166633c5cc789f5eb8c69' }
  'win32/pa-IN' { $checksum = '21b582f8fe3887ba01eff26ef2e186ff7874234464412c8750cef37d2f8e9987' }
  'win32/pl'    { $checksum = '46e473068294892fd1ea988894e54fd631859438e5032cbb380c00f9ec06e011' }
  'win32/pt-BR' { $checksum = 'a7faf6c49bcfbbfec509cf895b49cb28d0cb51d4302bd2110f507cecbfb888b1' }
  'win32/pt-PT' { $checksum = '8a3465c75ba20700ca86d8acd0dc61ff3b7d7ea50d5e57b8db048427a6e8fd68' }
  'win32/rm'    { $checksum = '82f40fd1fce8c87eb500112d54b5cd09ea5cb9537bd75ce81b98e74ee86e7bf7' }
  'win32/ro'    { $checksum = '819c99be6af7b0b134b58df0947a3a1c4ce1cf905eec4722dc062340e791b4d8' }
  'win32/ru'    { $checksum = 'd9725652d70cc175d7ed0974524183a9cb07b3c8a9dcefc1d70fe0f1488ba231' }
  'win32/sk'    { $checksum = '60a7d0f58f161367731b2712676e8b40accefa2dd008493a699c93f874a18af0' }
  'win32/sl'    { $checksum = '96697c772d6e3dd7cf757a0327e8225b3d8c20f5141aed6da3a374ebe9df7fae' }
  'win32/sq'    { $checksum = '3799eda3b7d621492d7c15ec1d1ceb3c70687d9ee42e6c37b2adf9c0f26f49e2' }
  'win32/sr'    { $checksum = '7bb874a5e32793a95196bec5e017c33f94e4a50174dc69743094a6af6ab81c3d' }
  'win32/sv-SE' { $checksum = 'dde05a5644ea9e7333f2d66f54eade6848c7ddb4dc2b504adb9ba63c83e88ea6' }
  'win32/th'    { $checksum = '72aeb4a6c720511e41abc6561467b65e05a9a8c033290d8800a8beec5cb34414' }
  'win32/tr'    { $checksum = 'ea676369925ef5e4317ca9a057f9a1ba2ad60680cb82a259a450e2907bcce266' }
  'win32/uk'    { $checksum = 'dca79963f3f0380504d4ac033289b9d81d1eea8ae631e653b5860978a054d328' }
  'win32/uz'    { $checksum = '9f3f8461284abc4d5e1a88797685419f2c6ad90057607ce3367114753deaad5e' }
  'win32/vi'    { $checksum = 'eaaa53fffc35db51d430a1c183fa1849b3af3f81f93fdf01e91c2feb986c1d6c' }
  'win32/zh-CN' { $checksum = 'd4a5a447dec0c2f8a8559b5b34d55de78b9c97d277f3579c9217fb463f1d6402' }
  'win32/zh-TW' { $checksum = 'ca4cbe3f5e0acaf2f89d71fde03b19e9781bd1ed4315540343aa946b44167250' }
  'win64/af'    { $checksum = 'd764980ee966b9b10349637b0e30fdff68c8bcc48e443ef1b6a0c55c6c57a72e' }
  'win64/ar'    { $checksum = 'b87631ad2e14039ebb5b2e8f910847124f4bc00ce1ad3f2a900c035a3e7c6843' }
  'win64/ast'   { $checksum = 'd06fe6aa571d93ed49d29d03c917d4eff23cf49b033a422c12bf8920ce15c23d' }
  'win64/be'    { $checksum = 'e9128ee8b4807cc7af0ba7267275b0dc452b095588596e6228637d65bb0c1f47' }
  'win64/bg'    { $checksum = '3a0ee4603f29c272a935b1c986a72046c17dd76a64abbf6328760885796d008c' }
  'win64/br'    { $checksum = 'b418f42ed0bd0d214306ac9cc752783e73a7342a2f6f8b2ff1a11cd88d972577' }
  'win64/ca'    { $checksum = 'c2f23b622ac154612ae42c0b56f2655913f6535db83dfe0a88dfbfb1d66934d5' }
  'win64/cak'   { $checksum = '063276b69ebab202126b2aa3806252c037c8aa0e3f536d0bb608bcc305be1e35' }
  'win64/cs'    { $checksum = 'aa3c0b05ad74527a0eb08cd2c5550f98d60868e48e27a2d5ee148d49816b181e' }
  'win64/cy'    { $checksum = '4a37f340a590f94792a205cbfc94eb40e5049c20f4277bcc77202b2fefcc58f8' }
  'win64/da'    { $checksum = '2726472cb83d0f4ba1c13ea0488de58ca64641f66ff82d15a437d03c4c75605f' }
  'win64/de'    { $checksum = '888a2f535503776e7ee6765aace1dae77a5d97dc2b5426aa3b97cdcd30015b12' }
  'win64/dsb'   { $checksum = '27dc82cbd16c2dc909dcff59cd6bd9ce743a02242caa5c4f7f073903d04e0cb9' }
  'win64/el'    { $checksum = '2c572a91348266f21463f1346f222a556d044367def54e5055c85afa1bfc37cd' }
  'win64/en-CA' { $checksum = '0bb32b00583929c3daaa849ddd285c4440ac71d8de60e58cab311ec07ec3e0cc' }
  'win64/en-GB' { $checksum = '8562f620a4371f35c1f204128360d0a8f890b59e29931547b9fcd3178cf89d3f' }
  'win64/en-US' { $checksum = '8301d46ba7c33be6db162d05fd753d3ca15e41b838663bdd4786f2b057d16456' }
  'win64/es-AR' { $checksum = '23793f633f3ed74f5e0c149bbc1e0d2381b8f8d2b9f3951dc5b98dc0f4b53ebc' }
  'win64/es-ES' { $checksum = '47f92acfc260254cdda453f096e32bd5a734e3a1c500f4edf4a78264a9b2f1e1' }
  'win64/es-MX' { $checksum = '64fe98dc8e250befd92bbb241e444cb77894479eaeaa87b0aeef9fe7563b928f' }
  'win64/et'    { $checksum = '54ddf8d0a411e93318e381baba046ced9d047e2f62c77e3e163d65e36a7281ae' }
  'win64/eu'    { $checksum = 'e599977b5102280adeb524c6e784099021a990ae285ca15b0e33544e47d8d409' }
  'win64/fi'    { $checksum = 'e68a2775175ab38c8925dc193ed27ca7746db56f0de0a9264187a05bdc621745' }
  'win64/fr'    { $checksum = 'cd0517f6e0f259e52148c862b07e7655f89285738a7fc22a65efeb9097372110' }
  'win64/fy-NL' { $checksum = 'bbcabe8d99a9aa876f3563dafac4655e98a1564147f1dcd718cdc9f01b1bcd1b' }
  'win64/ga-IE' { $checksum = 'bdcc6f2bd16efa1c0f26592ce9fcddb8b8f38f7b590f984c7712c99ca41526a4' }
  'win64/gd'    { $checksum = 'b5a52bd89acb9eaa8ba49dccd8fb5d7819e5174671477d8694f84a87e27e6568' }
  'win64/gl'    { $checksum = '2a8b1c81c6c8fb043129ccd22a3ebb84dbfddacc532a36b0c7c4752311dea58b' }
  'win64/he'    { $checksum = '9bfe3947b9a2554a064570e687e208848f53ddc5592579d72f037d6ce0b4b767' }
  'win64/hr'    { $checksum = '3c277aa05fa143e900c7c9746c60d1a1f0e0909c757124dc3d0abb68b5bdb48c' }
  'win64/hsb'   { $checksum = '4bf4d7912323ffcd5be8909a7d3dcdb2913e1dbad07a4005c7320722c3a358d0' }
  'win64/hu'    { $checksum = '494a46fc811b1db88d3bdf93ccab009a939a967deb2567e1ffd3b7c2a67e6f78' }
  'win64/hy-AM' { $checksum = 'a9eb312d9d2cba44dd0e16214147a376ef76074bedd1f3da208008e625404666' }
  'win64/id'    { $checksum = '40e6e9fba39ea84614ba2f5806f8c712efc686af8bd11de9beeeb0a36f1f2274' }
  'win64/is'    { $checksum = 'a535307de65f67507ed919366737cd9cbae7f7d6c592986e2692d27e2e63e201' }
  'win64/it'    { $checksum = '392bdc29cda3ae9b0f3f9856489d809178f89886e05f2a32f77d28ce75adbd1e' }
  'win64/ja'    { $checksum = '48649b47b62a3237661421255563cfa40030b0a4c1316de78ffc25314fe7e152' }
  'win64/ka'    { $checksum = 'b55e8260b2abef081ae355f960cf3b85c2868a227fdbea06cf675a87277014eb' }
  'win64/kab'   { $checksum = '580bc527826bc199c8566306dc69d02479322c7273b360b64bc60d337ac18f0c' }
  'win64/kk'    { $checksum = '0fa76c782e9fda688357f93df2e3c9b2c6a5d5eb15575413c4ec72215d8f03ff' }
  'win64/ko'    { $checksum = '322ae5d9b42f5eee8c8692fea61e4e332a8b4e9dca22c797951fe0158e4e27b4' }
  'win64/lt'    { $checksum = 'b8a9298fab5e3f6411277867d925afb3cbb2b934a7f93eabd6a5e02a1978cfe3' }
  'win64/lv'    { $checksum = 'd325825a0a26fd36568e3ea4ecf0ad06ea2467cece2429f81f99ec8c1d3595b7' }
  'win64/mk'    { $checksum = '4e45d7e83399baa1114f69dc34b594486129a6672595d9b225a14b828e803313' }
  'win64/ms'    { $checksum = 'f9b6448ff50192af1cb96d7dc5189f40c6bfc9edbf43c74a3a9a81a5e6726e49' }
  'win64/nb-NO' { $checksum = 'e63170419ad5351fdf45f5ed6b34fd4416c895d367422b74e03e54e798856ed0' }
  'win64/nl'    { $checksum = '0c7f9753f908b244ee348891c386fc887b866d4564f804ea728c0c58cdbe79aa' }
  'win64/nn-NO' { $checksum = 'b0019c9ba77a7f1ad527b875eb2cb715caa47cc8926a1ad1219cc4db6e896496' }
  'win64/pa-IN' { $checksum = 'a288f6717651c83c39d00ca4a8261f151636e8368e51575efeb7eda698ef7a81' }
  'win64/pl'    { $checksum = '750dd84487e26347e6636234667b441f9fcadfb4e22354ff8af60096de80a56e' }
  'win64/pt-BR' { $checksum = 'd2244e439b9cf7955272cc97cb0cbfe55832a56c913bfef1f8feafb2531f80e2' }
  'win64/pt-PT' { $checksum = 'c29db277ab50801282e9fa15a8d928f63822f596c9660d81ddb03bbd62984195' }
  'win64/rm'    { $checksum = 'ecf08b118596e7f6a0918656fdb6c2113329e5b994fb08ada1e7972d822f9750' }
  'win64/ro'    { $checksum = '90732f823e1719fb9cb7f891b746859c59fa63ec4962cdbe57e3b2ea7b5c1792' }
  'win64/ru'    { $checksum = '1165b9d6a58f979ef1dbcb5cc0c0a5336c3a938c3219d8fd90120e4e2b4c9805' }
  'win64/sk'    { $checksum = '9373afd618208199f69f128a704468717dd96b9fa42cabe5eebb8fa0a9ade460' }
  'win64/sl'    { $checksum = 'dbc753935e304d24d7f41a9a0a4d0ca051afbba027e424bcc7f4330291c14b98' }
  'win64/sq'    { $checksum = 'cf06be1f87045a3f0059646179bb56db9947774d5df42e881a8dee6e2261e179' }
  'win64/sr'    { $checksum = '7fbda047f525da666101578d8ae65664fde4fd5ff1bf63d2c3c8e1224d2583a1' }
  'win64/sv-SE' { $checksum = '3a8ae6968ad9676e79cbdb703760d5a2284ce91010fe6e56940e24b8ed62984f' }
  'win64/th'    { $checksum = 'adddd012bac1790b5333551a86827dd13a6758df483b2f2516014afb85656f10' }
  'win64/tr'    { $checksum = '3c793cf891140d287b045dda2f2a95d04468ca569765517ee6bdf6d644be44d6' }
  'win64/uk'    { $checksum = 'e579b53f555db3827c37e8e16819d6fce892fd7c77264cfc5b1b6fd1cf4de677' }
  'win64/uz'    { $checksum = '529b84a7df2dac18ea35d6a63395086fe0a1f4540803612224675dde4017ffbb' }
  'win64/vi'    { $checksum = 'b601a80315eca7cb8fd803be2fb72093755827d82263c7364a9a25619949af72' }
  'win64/zh-CN' { $checksum = '86c7e3c93ae708f7cb8ce7ae94ad3ea4d6f6162e9941d640ee6db95ce4af2a4e' }
  'win64/zh-TW' { $checksum = 'ceabf863ce7c1a631201b7630b319da608521402855a65d15f3415f7d7cb91db' }
  default       { throw "No Thunderbird Daily $version installer found for '$arch/$language'." }
}
# </checksums>

# en-US is the main build; the other languages are its l10n repacks
$folder = if ($language -eq 'en-US') { "$build-comm-central" } else { "$build-comm-central-l10n" }
$url    = "$baseUrl/$folder/thunderbird-$version.$language.$arch.installer.exe"

Install-ChocolateyPackage -PackageName $env:ChocolateyPackageName -FileType 'exe' -Url $url `
                          -Checksum $checksum -ChecksumType 'sha256' -SilentArgs '-ms' -ValidExitCodes @(0)
