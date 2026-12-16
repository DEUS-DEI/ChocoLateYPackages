$ErrorActionPreference = 'Stop'

# Fail instead of reporting a successful install that did nothing
if ([System.Environment]::OSVersion.Version -lt [version]'10.0') {
  throw 'Thunderbird requires Windows 10 or newer.'
}

$version = '163.0b4'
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
  'win32/af'    { $checksum = '1256240e1075cdb3311e3d9a14015ffa8b0372b65eddcad4afffa35f7f2b1a7d' }
  'win32/ar'    { $checksum = 'e6ff5babf27fe6336ec5da55fb346415d8121d594d708acfc4d13559faea3370' }
  'win32/ast'   { $checksum = '9c711cb4f2186de210ddc57398390603c31cb3057402f9ab70b0d01da18996fc' }
  'win32/be'    { $checksum = 'aac3fc4ebf13085044d63364e30c56f287c170ee2649891b3bf60b04d6cc2dd2' }
  'win32/bg'    { $checksum = '3822420a33d1f5ff7422450d30aaf3e567fa1ef1ae59757a70cfe854fb54c94d' }
  'win32/br'    { $checksum = 'a56bf473280250baf853d17b42995903a0627c71e135c809523dd450491c8842' }
  'win32/ca'    { $checksum = '44368509ff0c5eb0cdf8e350b2a6a1b3417efb4ef22723ddb66fe95198b0963b' }
  'win32/cak'   { $checksum = 'fad4ba209990b9c4f6a8413e5b1bae9b26428bc668aaca3a56a46f8beff6eec1' }
  'win32/cs'    { $checksum = '647285dd00721697e1babc80803c3f54c8c3194db51c4ff2ab1d13042cb3ce23' }
  'win32/cy'    { $checksum = 'a9b3523637ebfa1ec03a7fa0cd89a1e17fad9e3b8e644106965bca8bba13fbb9' }
  'win32/da'    { $checksum = 'a5c2233d6b38e08601ed4ae85a9fb12cd7bc78618ee61c31e8d6452c9169fc9d' }
  'win32/de'    { $checksum = 'a46c777f5b9e147fa370723f6d4b3f272392a53fb31e54b08a6f22d4f28b9514' }
  'win32/dsb'   { $checksum = 'd81fb8ba7eb63f072449ac447ababb6b6632c13b904629c7c35884f4d85071ad' }
  'win32/el'    { $checksum = '6e5b782888fbd877a311f6174df41771d24f79ee9fca1ab0e677910998612d1f' }
  'win32/en-CA' { $checksum = '32c7060090e4698b474e998ecdc74dc7701c5eb10c6f0ac6a120c44c750d7a1a' }
  'win32/en-GB' { $checksum = '46eca8e7d4be2569abdc17a0f69e72672645df7ea73b3bd5eb1a3b334320f4da' }
  'win32/en-US' { $checksum = 'f15deea094b94526fb30a452cea112901a457e68b9ec545935c6feb022717b2c' }
  'win32/es-AR' { $checksum = 'd52be48fbae1974d5c7353c5811b46b21e13c5ccbca8fabd4bf6474c440571de' }
  'win32/es-ES' { $checksum = 'faf4189038d21dd32142fe132890d7a707c79bb7fe39cd5ba9a4489544b13c74' }
  'win32/es-MX' { $checksum = 'a57b28ac5f03b13cc84a4626121581357acd8a0e1606056327b83fa0f5f7a441' }
  'win32/et'    { $checksum = '5e03f53081353d5195d5265f057d4866eed20e8e350ad70ef60d77aa8bcf4684' }
  'win32/eu'    { $checksum = '62d5fd84a782a7dec7473c85f664d5a603ad11fc987c58552a011efed883fd35' }
  'win32/fi'    { $checksum = '591c0d1181d70a1df4a1662e4c34555f8b948030aa5d0796dc162ee9e447c17a' }
  'win32/fr'    { $checksum = '132cfe716c784850fc42cba7446614e6bf8a31721ceca5d7296ac9092399252b' }
  'win32/fy-NL' { $checksum = '22291b5a795192f2c8f3e725eed8e54d63637cd35a0816c4b38a466578d505bf' }
  'win32/ga-IE' { $checksum = 'ad1785c96ec753dbd1f00af3c7dd1730c4e0221ff65d0e2c3854cba9cfb8047d' }
  'win32/gd'    { $checksum = '5a95ce74e45fdd42a7c1affb6405f9c6e72375d91e07a3590e0fe8be06bb4980' }
  'win32/gl'    { $checksum = '0a2d1b1fab4c3a1898626000d7a5c383931bcca7d0ee67ed148777d5afcef668' }
  'win32/he'    { $checksum = '8f45251ee022559992409993b0b956e32f012d2dcfdd6e63171d28689d990bd9' }
  'win32/hr'    { $checksum = '4af9daeeac4280c44d30438d05284134ed6c4798050918d8c6153d6eec43caf2' }
  'win32/hsb'   { $checksum = 'c8c5833f5b5a1fed2da449a11f81584b0f584f1fb55f7bd76bf81f4c06a83f48' }
  'win32/hu'    { $checksum = 'b6d6fe0ef36f6f580327d7ce05b927c849aa138741dda397289645a9292967f3' }
  'win32/hy-AM' { $checksum = '538431fb9942e860b7d84496b75cd6adb6e71115f17d95dfff6c509d5f822c24' }
  'win32/id'    { $checksum = '1ed7e059802967e8f96616f5d66fd054666e2334a8e21bbef5b67b1d55cde577' }
  'win32/is'    { $checksum = '11abe494a3d24606e47102e658c8b0d4d40d7b69f211d64261a09f9bec02cd9f' }
  'win32/it'    { $checksum = '1fe17178ee47a0b08a5b93f08bd6c01e52495c2ff5bc8f54b3246abc4a1942ea' }
  'win32/ja'    { $checksum = 'f2efac27ab282b976e6f943b6bd49d9b52ce21821aebf2a13f6d805eb2e0ad61' }
  'win32/ka'    { $checksum = 'a6847741bda6d51510efa188455d3b25cb716b952a49bad5c8c2e7407fb14ff2' }
  'win32/kab'   { $checksum = '6f9b6129eb4301562e93ffbf9315061bc2c1664aa9d3a67e68e641256aa528df' }
  'win32/kk'    { $checksum = 'f3373b0e1500f16b1666c34a0bc849307673d895b65eb3b90b60d57743bb64f2' }
  'win32/ko'    { $checksum = '91e81c45387e8a0648749861b89b892a244032ba02dffcf6eb1f6169a9ec096a' }
  'win32/lt'    { $checksum = '11fb5b7e20bce47ffee1a82208040ebd1a970962211342cd1b2855c20595c4da' }
  'win32/lv'    { $checksum = '9d962c8cc1d851659d813501b7a0762098d734fad8b4d9884e9d07d77278ec30' }
  'win32/ms'    { $checksum = '93fc7230621c9660d702ba471d6dd111c2f37f827c4334d6f2923828f477fb83' }
  'win32/nb-NO' { $checksum = '2a322675999071ea1976fda2dca72caf5dd01643c6b7ec2af98dcc978c569c39' }
  'win32/nl'    { $checksum = 'e3b414f12ec27c1fdc24a20730ab8ea7124d4b7f4a712d1aa495d0359e1c301d' }
  'win32/nn-NO' { $checksum = 'ea8ad03cd26cb57d8d9ff7ba80f714ec436286b8a43fd8f70d209b7b3dbf2168' }
  'win32/pa-IN' { $checksum = '349a12ede9226d4a0934770f4223b128386212550ee3c3479ad71e8759e5d3d0' }
  'win32/pl'    { $checksum = '2125393091cafe603036422b108ea4a1e36214b418936a2790712d416689aeb4' }
  'win32/pt-BR' { $checksum = 'cae3ed6403546a766a9e22ded3b56ce7bc7123c75bc52cecc66e063817d8a9af' }
  'win32/pt-PT' { $checksum = '77d56bc1bcd247a722a2614e322aa08b2e7efc23f2badc233be19006a8f6b1d3' }
  'win32/rm'    { $checksum = '42a7a39e88e84abd95d057e2f93082b274ef930d80b05f3557fdc5dd24ba5ef0' }
  'win32/ro'    { $checksum = 'b404538b70d23c2d3efd22d3a5482b64154a654257242f82b5e1a521c313d9be' }
  'win32/ru'    { $checksum = '275105e7ceedb1911a80879ed5e55843b4ad6fa2a928c94966d6c4f82fc39056' }
  'win32/sk'    { $checksum = 'b09cdcccc46005c4a48dd0fe562ca93978550cb9187dc40ad78b67831f43a370' }
  'win32/sl'    { $checksum = '69bf02c150c808123b41846d9a644c7e425c32b4e7335ac0ac979216bff60cf7' }
  'win32/sq'    { $checksum = '3bdbd2955e56343950dc2f8efb1913f9ea23e8361e081de1866e00f53d939b98' }
  'win32/sr'    { $checksum = '866c7e8065a62a17cbad2426bb33304b50c3bfe4a9dce222107fb0a829b932de' }
  'win32/sv-SE' { $checksum = '7c30e6103f4b56c1f5ef36ffaece6b537003371d52c0d694706581d4e3915062' }
  'win32/th'    { $checksum = 'ce64caa807c239a7895ba50a82de0571d7ada273f5f32845b3233e4e69d6d744' }
  'win32/tr'    { $checksum = '0d2440cdcce48ef5af99d0fa8734b5386ee93df757e6369164a2af39ba53fcef' }
  'win32/uk'    { $checksum = '256f284cb0be2d794e4c66b301514f748c62fbffb6fe016e39721a074192c66b' }
  'win32/uz'    { $checksum = '0c95a52f0e86b008220225421e4074c0b161d0399aeca9165cfc4f9d3179a422' }
  'win32/vi'    { $checksum = '45c1533ebb9a6c76ab07f6aa6fc04eef3d5cb80006c8c36fc224ee742c5deaeb' }
  'win32/zh-CN' { $checksum = 'e77d0540e7802cb6672fae2f3a9843947278e0fccb1d1b8db35f2f5782598073' }
  'win32/zh-TW' { $checksum = '5c76e8f2155ed38d20042f85d4256792226c11cfad2c144a3888ec17321423bf' }
  'win64/af'    { $checksum = 'b126e00a17656781d7d96ec2eadcd8ae23e5a44ddb83c87c2e91f48bb1a58e43' }
  'win64/ar'    { $checksum = 'bdffc5a55deaf773a2cebed5b6af129f5c29388a9f31383f2e149be3bde5c747' }
  'win64/ast'   { $checksum = '6dfbd9a5272478c2ec97bf4264eda9aed75ca036e63d0ac12fe95200ed4e1688' }
  'win64/be'    { $checksum = 'bde7bd14d52a697e66c42cd65d293a773cb74a013a0355a0c40867a21c3ddfe6' }
  'win64/bg'    { $checksum = '8ad73f1e58bcabcaa3473b3e21a1c64b991b0c1ae1d678e75cf044cbc820148c' }
  'win64/br'    { $checksum = '964fb39e475368623e3479c73ff0fb0b25756b42b2a969c09afbbcd0982e190a' }
  'win64/ca'    { $checksum = '783f937b40ff188e63962c4d65db821ec4a0d385ba8d651f224ddb0f9c264522' }
  'win64/cak'   { $checksum = '57607b93519b08586f18ba6cbcc16bf774025f62319ab3b021b90734c1a29eef' }
  'win64/cs'    { $checksum = 'e859acac9b9d6d7d1d08d89ab18057abb75d69288c6aefd46cb6c938cd7b028b' }
  'win64/cy'    { $checksum = '3768718505a7986135d49b69004b6bf8cf6a56865cd0ca657ab6036b4a0e5dd3' }
  'win64/da'    { $checksum = '46cdbe77b85a9962b62c8e2ffeac9809f8cd12fc5355913549814b7270ec0d73' }
  'win64/de'    { $checksum = 'ffade32b5bc1b815efcb054aa8b3b59eeb64756cd35956d57d09c458523eb8fb' }
  'win64/dsb'   { $checksum = '0d6bab28e38f083867eaffc3c236312ae232e147258f6e57146275b375607106' }
  'win64/el'    { $checksum = 'bb7365f3505765742f6b9212d5a9ce62a82ec1630f266605aaf759054abaddb1' }
  'win64/en-CA' { $checksum = '3dcb62a19603fd71f567a4fdf2d97dd715aa16a292b36789ad56f89a6b405cd3' }
  'win64/en-GB' { $checksum = 'd460a7403abbe0e44e72873634312899f415e4f8b8d89cdd446830833ba6c642' }
  'win64/en-US' { $checksum = '610b6b0e11dc55286bc37a2a68e3ae9ce895d7a8ee06d79886e8b2ddcb82b9d8' }
  'win64/es-AR' { $checksum = 'd5c17c9e41f647bb6f0a216315ab294afbd2dcc4e3233b75ca7265075e3c0ab3' }
  'win64/es-ES' { $checksum = '0044370435788c13d3d5652fd0e91d73ab03ac5fea5c2fcb1a47a263b2e5a778' }
  'win64/es-MX' { $checksum = 'b7938587468f0eeadb7aa4d7479933cfabf137e8b6316c612489b33be9888dea' }
  'win64/et'    { $checksum = 'd40bf79fc0a040619b15c112cd96234e15be4d4425782c0bb748a34663e88e0e' }
  'win64/eu'    { $checksum = '1a6604afeaf1cdb2a07fb31319092580322e0bec22c2bb69788e316feb40867e' }
  'win64/fi'    { $checksum = '2dabcd9857e40ea01437b273b10c05df3102b364a1baf576360c0b2d23d8cf6b' }
  'win64/fr'    { $checksum = '2c114d3319deb23b9176e381f187996b4b3dd56c4ee27403e20f7ac7758afc23' }
  'win64/fy-NL' { $checksum = 'ef4f2a0550c9fe384fdede0146a49c358cf8edb47e857ea9c160ad7fbd9f66ff' }
  'win64/ga-IE' { $checksum = 'b91f1e5b4486c8ddf432998eb04de2cdfe095ed61d410a95100a597f81431b2e' }
  'win64/gd'    { $checksum = '50a52e42bb049d1b547269f94200fb63bdc3062a3cb86535ccbf52910901ae1b' }
  'win64/gl'    { $checksum = '3b75135a695c15a0f00ba2c519540f4427fae86a34a1996e0ee493cb25515022' }
  'win64/he'    { $checksum = 'ab9f13733ad01cf6388183e62f1a110c59bb7c04564a6c2cd23551e9a95ef82e' }
  'win64/hr'    { $checksum = 'f453254e3a860fb059658d3919ecdef6a9178d8263ff54996735d83358e2a5c2' }
  'win64/hsb'   { $checksum = 'f640cf2ceadf68883503e8b5da29225c9644ce28730c346ef0acfb05b98f8a19' }
  'win64/hu'    { $checksum = 'def6f6e1479ce3d4473d79538dcc48612da70b4c83c684c8a0eee6d6ddb88f13' }
  'win64/hy-AM' { $checksum = '2148625ae832196ae419ccdac06cde002eb84b0b2eddea6d14249b89a5358790' }
  'win64/id'    { $checksum = '67722a74265b04419dc0ea330d79837a370ceff4a4e797afd17acf5fa9f0e9c3' }
  'win64/is'    { $checksum = 'a950d59c2d41dc870a2cc6cc7d3f69361fdc6025ebae751358e6da36d0ace0e7' }
  'win64/it'    { $checksum = 'ce8f25ed503106076a1978f8d8cedb1b1a4d78bd1e8fcec8cb54300767d3f90b' }
  'win64/ja'    { $checksum = 'ac4d798f334aa291eadf12638ed296c435aa4e0a0782ce153a82ab6cb8d0a81c' }
  'win64/ka'    { $checksum = 'f11e2916c84987c0c0f1b3452afe3594f764d4b9537e101014f75fb1b7fd5ed8' }
  'win64/kab'   { $checksum = '699045a7e67786fc1a8e4fad6ffd1aabc08be636f106204ce42ba856fe084041' }
  'win64/kk'    { $checksum = '7b057ec55e993aab24ed6631f7e9fa366fa5082844e3acefc18043b61ce77c13' }
  'win64/ko'    { $checksum = 'bdcfb386f4b5f2a038d56a03cbfe76d2df4f8468078624ba8b0d85016b0007e3' }
  'win64/lt'    { $checksum = '256975582be81996149d69c0b3b2a978218f6bbfaa256928ca3f4e97ca80f2ea' }
  'win64/lv'    { $checksum = 'cc6074d91fb76a08f0da654c1853a487fff0fc47a787c86d8f0de4bcbc3bf391' }
  'win64/ms'    { $checksum = '0f110bc2cc90ac5c7dcd041fb0773d8e9d21cbcd28ce8efceb39bb34e6d8ce27' }
  'win64/nb-NO' { $checksum = '46a2099d313808b33d8de255a21fc113491ed4a3211066cfc187ae9baf3ef903' }
  'win64/nl'    { $checksum = '244aa296e73646678d1b649bfbf763db9903cfb6b3f88290aae84a0e96ee58e7' }
  'win64/nn-NO' { $checksum = '03e2b4ce37da33e41640c0cb7c5c23598785fe4d1b031df27fd6ece9c599d349' }
  'win64/pa-IN' { $checksum = 'cd4d71581bba30f6748e3df4d912c8e88a55d900084d3bb2851c167d502ac662' }
  'win64/pl'    { $checksum = 'fce68bf6c391ab7a07bb8aef118200fd41fd67711d2c68ca60c37124adbda21d' }
  'win64/pt-BR' { $checksum = '9f678dad284e4be4b068fa31384797096992e4eecd50418fef59ad31146491be' }
  'win64/pt-PT' { $checksum = '1174ce14d34fb90d3e7b0d09798da032694554b66b423a359ec5fa8587016b70' }
  'win64/rm'    { $checksum = '4e2b3c7404c4883033a549b75f63d0d21fc2144ac61ad3dbd4defc48e661dbf5' }
  'win64/ro'    { $checksum = '9cdc56ffbf5e1923a674e955726392a4435a8b7f93f5bf66cbd4a5b6db652b36' }
  'win64/ru'    { $checksum = '032627e7bb6e0b138b7b6a13d61d4b6d5f7e8113d9637f5fc8834c6df0833170' }
  'win64/sk'    { $checksum = '17965136acd72e25060474efb39e003c2e2567e8d57c92b4723c1f862b6defec' }
  'win64/sl'    { $checksum = '5811071e28ec8421717d0321f39d2a6415df2f0065a261e05e1ad6c8d31323b5' }
  'win64/sq'    { $checksum = '0c4edd0cd913e83e1898f9ee2ac52283f1a533278fa492f54e92ef3841af9885' }
  'win64/sr'    { $checksum = '960cd8859ef29f7528eb32a11477816a04abe142466ba3843dd34c0826edba10' }
  'win64/sv-SE' { $checksum = '2bfff71494a851db5115991dcd2900368062b05095a46ed925806b5da896e33d' }
  'win64/th'    { $checksum = '962acbb4632278dae9f7dcceaecc35165936b1a069b23c1c8b1ac612d6d06235' }
  'win64/tr'    { $checksum = '7b3be609ad046f3f5c6f661cdba81e234e4f8a0db1fca97e5c8fa50ad95415d6' }
  'win64/uk'    { $checksum = '776fc6309f322f2b0b621ffeb1f82aeff4cb40e44984ad301daeddd220e3cbed' }
  'win64/uz'    { $checksum = '28b62ba1edcb24e508043da7ddb20b73f3fcf8a2a425dc8216e0aa2648dcc751' }
  'win64/vi'    { $checksum = '2c7cacefad93c02d4a640a0eec4b8123c3fdaf3bae80886498f94dddbe6a372a' }
  'win64/zh-CN' { $checksum = '0bed4b88235899f0697a27515c340c31b0809dc4d103c67a455619a3ef2a1389' }
  'win64/zh-TW' { $checksum = '0e562627f320084026f1ef6cd57a4e89bd4513bac2780b0ea96d8f1a30ba10d7' }
  default       { throw "No Thunderbird $version installer found for '$arch/$language'." }
}
# </checksums>

$url = "$baseUrl/$arch/$language/Thunderbird%20Setup%20$version.exe"

Install-ChocolateyPackage -PackageName $env:ChocolateyPackageName -FileType 'exe' -Url $url `
                          -Checksum $checksum -ChecksumType 'sha256' -SilentArgs '-ms' -ValidExitCodes @(0)
