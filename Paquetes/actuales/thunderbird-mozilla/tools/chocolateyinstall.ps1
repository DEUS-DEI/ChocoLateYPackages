$ErrorActionPreference = 'Stop'

# Fail instead of reporting a successful install that did nothing
if ([System.Environment]::OSVersion.Version -lt [version]'10.0') {
  throw 'Thunderbird requires Windows 10 or newer.'
}

$version = '163.0b2'
$baseUrl = "https://download-installer.cdn.mozilla.net/pub/thunderbird/releases/$version"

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

# Languages of the installers Mozilla publishes for this version, from its SHA256SUMS (block written by update.ps1)
# <languages>
$languages = @{
  win32 = @(
    'af', 'ar', 'ast', 'be', 'bg', 'br', 'ca', 'cak', 'cs', 'cy', 'da', 'de',
    'dsb', 'el', 'en-CA', 'en-GB', 'en-US', 'es-AR', 'es-ES', 'es-MX', 'et', 'eu', 'fi', 'fr',
    'fy-NL', 'ga-IE', 'gd', 'gl', 'he', 'hr', 'hsb', 'hu', 'hy-AM', 'id', 'is', 'it',
    'ja', 'ka', 'kab', 'kk', 'ko', 'lt', 'lv', 'ms', 'nb-NO', 'nl', 'nn-NO', 'pa-IN',
    'pl', 'pt-BR', 'pt-PT', 'rm', 'ro', 'ru', 'sk', 'sl', 'sq', 'sr', 'sv-SE', 'th',
    'tr', 'uk', 'uz', 'vi', 'zh-CN', 'zh-TW'
  )
  win64 = @(
    'af', 'ar', 'ast', 'be', 'bg', 'br', 'ca', 'cak', 'cs', 'cy', 'da', 'de',
    'dsb', 'el', 'en-CA', 'en-GB', 'en-US', 'es-AR', 'es-ES', 'es-MX', 'et', 'eu', 'fi', 'fr',
    'fy-NL', 'ga-IE', 'gd', 'gl', 'he', 'hr', 'hsb', 'hu', 'hy-AM', 'id', 'is', 'it',
    'ja', 'ka', 'kab', 'kk', 'ko', 'lt', 'lv', 'ms', 'nb-NO', 'nl', 'nn-NO', 'pa-IN',
    'pl', 'pt-BR', 'pt-PT', 'rm', 'ro', 'ru', 'sk', 'sl', 'sq', 'sr', 'sv-SE', 'th',
    'tr', 'uk', 'uz', 'vi', 'zh-CN', 'zh-TW'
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
if (-not $language) { throw "No Thunderbird $version installer found for architecture '$arch'." }
# Also warn when an explicit /Language gets a variant (es-CO -> es-AR); the automatic choice stays quiet
if ($language.Split('-')[0] -ne $requested[0].Split('-')[0] -or ($pp['Language'] -and $language -ne $pp['Language'])) {
  Write-Warning "Language '$($requested[0])' is not available for Thunderbird $version; installing '$language'."
}

# sha256 of that installer, from the same SHA256SUMS (block written by update.ps1). Every checksum is a
# literal: Chocolatey's package validator (rule CPMR0073) rejects a download whose checksum it cannot read here.
# <checksums>
switch ("$arch/$language") {
  'win32/af'    { $checksum = '09b3f8a5aedc6bbf58fdac08d9ab801d34d655f9788a1bbcd5984a0084720f25' }
  'win32/ar'    { $checksum = 'c9dab27acc00323ed826747115e9f80c69fc2228933cbf16333600017d8d0e1b' }
  'win32/ast'   { $checksum = '778c61562c1e2d8c5b069c3a4a2c80371f768276f819a0cffd1076dbd94e4902' }
  'win32/be'    { $checksum = '234955617997bc656885dfafef451eaa0d28adf743ef3940b99ba694ce66c061' }
  'win32/bg'    { $checksum = '0a1400def0761ac2a9e724b6a9d92e16140be3815688e10938464611ad2d071c' }
  'win32/br'    { $checksum = '3808c6c268299f722ee7a0b9c2f7c4775fdaf2cbe23f86e3446a79d4d85dc587' }
  'win32/ca'    { $checksum = 'bba7c7fb843f1f423587c61a00fa3190dd727928c248c9a66886da28ed02bb71' }
  'win32/cak'   { $checksum = 'dfeaa775796c3c18b9d6def1a95aa425cacb554895e1fb4d3d5ea81f2715ebcd' }
  'win32/cs'    { $checksum = '237ab7286e41ca20af37b82468f14f8ff8a53ba9e3dd1860ec7df3cbc4c9d1f0' }
  'win32/cy'    { $checksum = '91bef0905f643fe35d79d9f814820258210a0bb5d3c6a971e32ab00dd5d71a15' }
  'win32/da'    { $checksum = 'dbacc27e40edf2f11c06419bc039c06e60bbbd9f18ddc361bd433feb76b8cae8' }
  'win32/de'    { $checksum = '9f3d898f31402cf61bc0d2ddedb55fae232ac9b45dfc1a6cc9e7066dcfa8eb2c' }
  'win32/dsb'   { $checksum = '55379d75e9294e049f40d84cd029cde6f7b3377c00a96e1406ac3d7c9579fda4' }
  'win32/el'    { $checksum = '8171efcc6ef4c988271614723b5096b7be6b377562b04ea172cca73f93baf7b0' }
  'win32/en-CA' { $checksum = '406012f0536a013c4543cb36d5e460215e0516b464d168a797ddd58878e5bc2c' }
  'win32/en-GB' { $checksum = 'ba42cd5d01725a3531f1e101aa86d8115667bdc482c4794b994ad369c2e98d51' }
  'win32/en-US' { $checksum = '0dfbc25cad13fbf8a9d0909d81b0125b002935bd03f03d93556eb4b19cac3ea7' }
  'win32/es-AR' { $checksum = 'e0ba1e4c14b6933666737c86c86fd725fd3a9ef01e061400294c9e0204ad39a4' }
  'win32/es-ES' { $checksum = '5192fdc67343df0968cee697b445f79653fc097fd5eabff55d82bfc73f1e8d5b' }
  'win32/es-MX' { $checksum = '30ed21db849563430d245fd65c5bbd689c2b1c475c9754e048b6894ef0f28569' }
  'win32/et'    { $checksum = '493154fe77ced6143b6e7540765a0304877c59e21cb2e16a8be778771c6c59e6' }
  'win32/eu'    { $checksum = '20be510304062a067ada9166c5947b845f3e11a0fdec92b8cbda63ac78d69b29' }
  'win32/fi'    { $checksum = 'f8641bb78b9cd22cf9c0c5b9c393235b31f3610b1845b2ea273c9ba54ea87cc0' }
  'win32/fr'    { $checksum = '33dfdf57a399cf45f0df98f4950d945a889d0da3c226423c3554b5d45666dd9d' }
  'win32/fy-NL' { $checksum = '87ba1c87e01118c2a95e32edc7882b025f1bd4f86dd6a8771a7b857616f66546' }
  'win32/ga-IE' { $checksum = '06017a70eb29a623d16d9cc36f34cf2397d3955bd9ad09256a0fcb317bb96b34' }
  'win32/gd'    { $checksum = '007499d623d2cc6095404c2af8b019102a6d202de575a34e32cba6ec50b10f9a' }
  'win32/gl'    { $checksum = '299d768dfb0ebd60d64ed93473a2aa22b20006376bf95079701953d02b7ce59e' }
  'win32/he'    { $checksum = '15d4fb9edb17b82bdff2e10b2de54fe71d8594b692d9da3d220bea1c37895580' }
  'win32/hr'    { $checksum = 'fe12a3bfa8d5197fb819de469035bdc8539f4ff4ce8c394e3935f6faa5086e48' }
  'win32/hsb'   { $checksum = '90230a37310ef11cbba6ea224254ea623226f5e0c45c40e40222d5beca2a6f78' }
  'win32/hu'    { $checksum = '972d62e9fdb079b316dc375e634d2627a18f8cbd1ac597ba9dda4d3cc5a4fe3f' }
  'win32/hy-AM' { $checksum = '8c3b3f5b2625e0e01bd334017cf2639144bc2afe6e62631806f1641327f3bba6' }
  'win32/id'    { $checksum = 'caceb23af8c4e51b5226355cee0fd21e0847e678b6aaeaa4a3ac2c30d7c21660' }
  'win32/is'    { $checksum = '2c93018b0c540860fca56579e4a61b231dc5b3f35317659d30a30b65a46b55d2' }
  'win32/it'    { $checksum = '44e017623bb4721e60c3267555c4b076b5b2065799974f73c73038b2d1005847' }
  'win32/ja'    { $checksum = 'a00716553a232ab13e6daae1666dde100ce2caa6fec6eff93742d923b631c133' }
  'win32/ka'    { $checksum = '3ac0106c74147507a4cdd00976fb30ad22fb05972d4b65286f0fa8b842767f88' }
  'win32/kab'   { $checksum = 'eaadccacfb4c73891c8c0545be81525b806462eff38b197fe4a4e67354aa84da' }
  'win32/kk'    { $checksum = 'e614a7ac59f12d2a1c340837e17418455d6f169843ff8a663ce958267b589dc1' }
  'win32/ko'    { $checksum = 'ef82cbb1242d29f5913e19f5ec337a3538f2ca5beceb8c4afc8861608b2d22e0' }
  'win32/lt'    { $checksum = '9b4c970f2844bc1d14f6c0ebd81f7ff71a0209c206d203992fcce6d74d05ffa2' }
  'win32/lv'    { $checksum = '4d251bf2f1e48ea01f5ac71c830b6ac2c5cd24c8bb5ded6024e6e7c91de3adcb' }
  'win32/ms'    { $checksum = '100d1c921f7c39ea224efd4f3135606b68dc7c71f287da75927dc0364a7b1413' }
  'win32/nb-NO' { $checksum = '28af3d677c1671427bbcaee3ff68c9e3f9b4aeee998e8e903e0ede35eba3435e' }
  'win32/nl'    { $checksum = '7773ac1572b3d4f64052b972dc88a59c50f82f33a2f4dbaab9c3920e2ae6924a' }
  'win32/nn-NO' { $checksum = '0d1d206f6a1da33a0a3102446fa4ea592fdfbf34e35438e0d38412c70e664d98' }
  'win32/pa-IN' { $checksum = '74a29f8b2c251599ea6923f8936ad6d77e851e51ed1071381720758be7bcf04a' }
  'win32/pl'    { $checksum = '88025f84bdca460a7ad7250eeedfce3b95797fe76b36f735e87fc16efbb20fdb' }
  'win32/pt-BR' { $checksum = '9f451f862e5aa86b1480a757de6fd7ad4aa5a0c16d21057f208116d53cad41df' }
  'win32/pt-PT' { $checksum = 'c55d98ffd8df65183df2abbe1808715b4f8447971682e7e5d3d9984bbb99dc93' }
  'win32/rm'    { $checksum = 'a6564bae1ed8290ecd8d98814b5122db4ede2557b8902aff85d4c468e1a17152' }
  'win32/ro'    { $checksum = 'e8aa17ea37895e035f558ace00dd699110722be24e8d418d61aaab516461bf04' }
  'win32/ru'    { $checksum = '587bc5e0efbe5b1c679e91eaf1c07f93f774c24e6a1e3abed0fc327d865ab84c' }
  'win32/sk'    { $checksum = '3a7c84f443c5bc97fdfdbd3f869b7c85be0bfec1c87e6fe3a64fdc2226040a4b' }
  'win32/sl'    { $checksum = '242c85dd9089266230e18c7bc1a1b53f838b0c64d8d6f83632b46a98e72e58dc' }
  'win32/sq'    { $checksum = 'adc69c6aa5ce85d23ac231f7891a83c6fc902702ff2bf2f1c32d1e2c1798eeaa' }
  'win32/sr'    { $checksum = '01845e497c869c64fdc709e7e066ba6370bc5352ca04c0654cb94a93ec14b725' }
  'win32/sv-SE' { $checksum = '1042d7fcefd170a98099da0dd45cb03b3b59e250490407f6d6395876e0a9c45c' }
  'win32/th'    { $checksum = '43b19f67013455279041c8fa461456404474223605040cb599d99fbb9cb6a1b0' }
  'win32/tr'    { $checksum = '1c004e93ec8bef33c6f6c8f68588d07795deadb528a9ca85d642d2d0130a3905' }
  'win32/uk'    { $checksum = 'aefe36acc074558a0083bf5d03c813ee1842aa412b11781af741d4b5166e4df7' }
  'win32/uz'    { $checksum = '155f114c745578ed2125eff3c3ada65c46f88baa402c359a03dffab4ef1ae171' }
  'win32/vi'    { $checksum = '5ebb9a417a4e7d60a4c03398a7e93ba17a36143701582a9ad4a2a26869621f28' }
  'win32/zh-CN' { $checksum = '2fe11986d6bc3b3b64ac5d546a06be9522ec3060c5a914b34b565164aa502fc5' }
  'win32/zh-TW' { $checksum = 'd916ed6bf2163f83c02e088ffdae5ef5207b384644f79fdeabb1be0ad19de25d' }
  'win64/af'    { $checksum = '8ba48460ec0efde0bb60440f1c9feed4c805a5e336d4199cd75d910a390bdc7e' }
  'win64/ar'    { $checksum = '41d52733ec364e6932eda9984ecd795b2844672088cfcabcac7baa51134304d0' }
  'win64/ast'   { $checksum = 'd351701a716d8e61226d2c8f9f26779f0a19b9c0a769f4c4c9cdcdc26fd7473d' }
  'win64/be'    { $checksum = '9a36c6f869d1c5e38f2ea8417b75268b25ac0c0cdc71daf9cd6cb9dd27f197e4' }
  'win64/bg'    { $checksum = 'faa21c49223920f328f71264f37dd699a91fd88e6b7e809a9f6160c937e63843' }
  'win64/br'    { $checksum = '7286137f54f0730c7f59de946c7caf5fb2346bd9d2bf2a0ccd63637fd8b247e1' }
  'win64/ca'    { $checksum = 'bbd7410c1c66f73d209af11dd1e329c3101e96cb1d1d4bc2f4791a1076cb5a2a' }
  'win64/cak'   { $checksum = 'ceda692c2deea0bf021bf6fede061744b008299ff01d2a28be9b1e516abd0bec' }
  'win64/cs'    { $checksum = 'b7b6322ccbf8f38f40173a1298afb2c0bdf0130f3a2ec432a12c91622ea3d609' }
  'win64/cy'    { $checksum = '92aed7573805427a32dc46be564f5fac5cfc9ca787daedd662c243ad8c53e080' }
  'win64/da'    { $checksum = '76dde5d63cb35a0bc57ca8a9e4938d33d62816d43c85ab86f2099293f581da21' }
  'win64/de'    { $checksum = 'ac139abebd5d37a33252b06bf8477d4497be743d9751e2c009bcbcac2071bbbd' }
  'win64/dsb'   { $checksum = '8459008237ac74f1e89823521e4376364f999924cfafa41a760ad60a91ec5816' }
  'win64/el'    { $checksum = 'a48938cd13bc580e47b337324966fa108cd9f904e3afaa0b63f3abd0dac27c28' }
  'win64/en-CA' { $checksum = '1f4aa17517fe4cfdf7f3f13f7e826b264b3eec726061b1a2e809d3af455be789' }
  'win64/en-GB' { $checksum = 'f54687ac2f8967df2a2cd42407779c81ba3f18735a798e33ab55081a6f2416be' }
  'win64/en-US' { $checksum = 'a8dfa8b08da1645bfb5869b0bbe71fbcc606c5a81d256db4db403e7088cac0c9' }
  'win64/es-AR' { $checksum = 'ee7cbd2c896e862ee5856515d90316e4867d1b2075ea47e745f32d3e3969b51f' }
  'win64/es-ES' { $checksum = '76b4bc0c1585d0d92bc95ded2fcbd6f926159b6943fb850af93eb9d362b04666' }
  'win64/es-MX' { $checksum = 'c96c72bf0192fa7411c39eed4432a16e7ffeabf8ba70ec671f6f389e0351c431' }
  'win64/et'    { $checksum = '29b5751d4cba9449f18d00941435a04379c09ac4481585c51dc7e2ca31229593' }
  'win64/eu'    { $checksum = 'cd253aeda91397a1400cdf32e2ba0833221bb3c002e64a43a1d31e283b4b7b63' }
  'win64/fi'    { $checksum = '7013111d9c2264082730212197740e3f492cb44529e1f69c8be075754c0b63e3' }
  'win64/fr'    { $checksum = '8408fdeb95a47bb604b87132d3e98e9c993a5e364460814b099e42d60ef9dffc' }
  'win64/fy-NL' { $checksum = '2b6bb741aa56ed160d1015a0ce3299eeed5f1d8a59f0ba5dacc1bb751b87efea' }
  'win64/ga-IE' { $checksum = 'de4d02ccce69387c9a7642ead65d22951dd1c5882e1b952cd488386b902d71e0' }
  'win64/gd'    { $checksum = '7a8093f09b1b239496b599e414ae846217bb5b0a9b06f96cb96598bcfba111ab' }
  'win64/gl'    { $checksum = 'bd3194e61c4ae317ed8eb53ce0d47f2090ba83892a648bec55912c091b35411b' }
  'win64/he'    { $checksum = 'a2fe1548134b04649e64dba15a7caad62640dcfce69942599037fd3198b70cfe' }
  'win64/hr'    { $checksum = '5430c3f10925d2e9741d7710bcdf9c4123f4490c586f068995c6b704f33ab45d' }
  'win64/hsb'   { $checksum = '0919c954536aa0018856dad37104ab818cf28338ab37b2ce5109de2fa783e9af' }
  'win64/hu'    { $checksum = 'cbd60e3bd7d6954ed0c227ab33b9aff3873abbc22c00e572d455af4532294e6c' }
  'win64/hy-AM' { $checksum = '6230b32674e598733d21f2dfedd968939147d17d165d176ec000038586808a6e' }
  'win64/id'    { $checksum = '3b3959ae627e9635880af90fb8b0fc269f512c75537e99bd18a735bca6796f8f' }
  'win64/is'    { $checksum = '7bd716426b6b8a2d3c3898eadefc9fc2ca7d8b3a1cfe514f3aa8b031e9711c25' }
  'win64/it'    { $checksum = '70651ac675920c20248af7b1a43889afc59ab8b126df3178c27a985c333456c2' }
  'win64/ja'    { $checksum = '9e4a0ba2bfd7e3258dc4a4ea4108dd14e9c6b316986e9bb0227be48a607cef57' }
  'win64/ka'    { $checksum = '47ed8e7ab88570c29f33df1253a6796dd3946125d7dc9f5de5b41bc749e01ad4' }
  'win64/kab'   { $checksum = '0c5cb2dd1f6d0a213c3da13bda490ebb3170df9af92929fd8e4b36f0ad682f88' }
  'win64/kk'    { $checksum = 'be1389cb0058eca6b1b6581da98a311b5649f0ac337b5fde2adff138504e38b7' }
  'win64/ko'    { $checksum = 'dcadcb2a223f95a9a35bdc50c7df18a228d7b9a0f3c328fa27b905fac3a7ff30' }
  'win64/lt'    { $checksum = '5a57e1c3e4570ddfbd14b19ffdda91cec058e3dbf3723886b19f0a3f7cd44c33' }
  'win64/lv'    { $checksum = '579c9ba359067307cfb6d7cfc66d4dadb323821325cab170ca0f35a1e4032ae5' }
  'win64/ms'    { $checksum = '886d3d069d2fa5fb56c1f17dcb5bdc5772e3c5c0b396d9128405f44449af8b6d' }
  'win64/nb-NO' { $checksum = '6cc2b91bd4a9d54ab9fdc8afad9595e58b7ddc23887c404c8a59aaf35f9964a1' }
  'win64/nl'    { $checksum = '168dba334a11b6d1e1b4ac9aad8827ee06789ba8c697806189c03ab9c1949253' }
  'win64/nn-NO' { $checksum = 'abdc34fe46f5541eea3ab213dba15349f1d398c130f047638a4ccf7db5081868' }
  'win64/pa-IN' { $checksum = '0a15e5df5b5e229793ac08162a707c51cb69c2e583da04551d8e8ccf77dd9659' }
  'win64/pl'    { $checksum = '578eafaf9bb8d4ed7048e2d40d9603a8888fd601a6b68ff13bfd51ea683eee89' }
  'win64/pt-BR' { $checksum = '06d0746fc9b021089616dad3cdc3db69085aa592bc62d97387d4b23a8028ecf6' }
  'win64/pt-PT' { $checksum = 'caec7bf945807f0490500eeeeca2a6c566c30ab6c440705d3517627881a54004' }
  'win64/rm'    { $checksum = '6ceb51c936bf2043eebd352035e0a502bf8f62c2e74de77c71f0804050e33ea8' }
  'win64/ro'    { $checksum = 'd2fdeb774a7cd1135290b6aed44ce8f2388ed9ddac3aca4e28f650d2e499f725' }
  'win64/ru'    { $checksum = 'd51ae37374231593c82ad8f9bbbad621be5fda65c02d2fddf1510e090c37b7e9' }
  'win64/sk'    { $checksum = 'a593a65eee589b74079359b8e8b83379f6274759c240124ccb82a0ff10b76b2b' }
  'win64/sl'    { $checksum = '89247487c72bbf757fd8148f248644ed14639c191e72e9ebfd1c8ba203909997' }
  'win64/sq'    { $checksum = '8b158cd6770f9f734fccc557987f5abf53aafa85dedf2c608045bccf0787f8d5' }
  'win64/sr'    { $checksum = '9dd891d6c9d008b920b29cb20d8b5bf868a687647bfe5cdb4437011451f0880c' }
  'win64/sv-SE' { $checksum = 'fc8ac1ef3f86ad28a14c716519948079743c576733fe8f4f2600c89abae52cf0' }
  'win64/th'    { $checksum = '804af50cb0374b769eae450fb8ef9d6f8d432ff275d2920eee4bb91f78341c85' }
  'win64/tr'    { $checksum = '13461d04922ca788d124f8aeb6f6f3bf0ebe569359bd1b407bfc03b92dfaf650' }
  'win64/uk'    { $checksum = 'a3a0551d6e74574d4a96563c48154b639f4ee142bab62b1c33c07ec3c837ee8a' }
  'win64/uz'    { $checksum = 'a17f92b5be99ff979cc69dddb3d9a466fd2cc6a751d052b1779e004a330c8f07' }
  'win64/vi'    { $checksum = '2c1a732d4f0803fd7fd70cadc24e50f8030efcb16a68afebeaf0ffd5b5e7fa5f' }
  'win64/zh-CN' { $checksum = '3ebc78d10bbfc6e570d020e6df24813d15a33864c9689381966eaeb64ceb75fc' }
  'win64/zh-TW' { $checksum = '200d109f0681ce9d9271c8ceaa647e83ec109360a9cce1943bc40ea174979557' }
  default       { throw "No Thunderbird $version installer found for '$arch/$language'." }
}
# </checksums>

$url = "$baseUrl/$arch/$language/Thunderbird%20Setup%20$version.exe"

Install-ChocolateyPackage -PackageName $env:ChocolateyPackageName -FileType 'exe' -Url $url `
                          -Checksum $checksum -ChecksumType 'sha256' -SilentArgs '-ms' -ValidExitCodes @(0)
