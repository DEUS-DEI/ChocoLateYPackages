$ErrorActionPreference = 'Stop'

# Fail instead of reporting a successful install that did nothing
if ([System.Environment]::OSVersion.Version -lt [version]'10.0') {
  throw 'Thunderbird requires Windows 10 or newer.'
}

$version = '163.0b3'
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
  'win32/af'    { $checksum = '55662cefbf344ccc3bb06b9d4d3f6f3d965aac856ff155efb3b2bd9af27e8f9d' }
  'win32/ar'    { $checksum = 'e7c3eb8d14e4b20f3211eaa1a4cc57f51ef86ce22fce0fe945f0957e2fb4f7a1' }
  'win32/ast'   { $checksum = 'af884b04f865838b6764fb9c2285c0eab3397afb657e4cbed122fb8a34ed2f51' }
  'win32/be'    { $checksum = 'b5fc72a5790e80140d5671f1f695930ee994a1cb2edaa55dc0cece0700b665c3' }
  'win32/bg'    { $checksum = '856843366f4f51f1908d8621cad7c44205f9c36d1d6e30c98655aa9be206c743' }
  'win32/br'    { $checksum = '70996e73fe375b6239e07f7e9e6b0da9dcd505a097e69232bc444801d0218a07' }
  'win32/ca'    { $checksum = '7356c11fcfd15575db69b9b4182ddd13950cf60887b9e5b1762317b9f9267a4f' }
  'win32/cak'   { $checksum = '290c2609b80c862f0f7e68900fc12c3881f773b8cbbf35e45f196698f46eb530' }
  'win32/cs'    { $checksum = '69f12e2f8afa941448c5da05fe91131a1315448bb713aeba6f5d49d75331b9d7' }
  'win32/cy'    { $checksum = 'ab42163d98d86ff38012c55c334d0e78db6d96d6fa7575a98f89692ba92cc0b6' }
  'win32/da'    { $checksum = 'a555bebaa13f5621d13f2e6a5cc3db0bd7e7006570e35c405e5968b076694336' }
  'win32/de'    { $checksum = 'f4eb92182c7b5b4689b0586f56e80cf99e6de852cc8beb7f9691403b667b5b08' }
  'win32/dsb'   { $checksum = '1104d7f11968320622eeca4908176850cf57bffd467ca0f0fb4fa9281dd1ce96' }
  'win32/el'    { $checksum = 'b00c244165734b8857b1545fb029891a8ca8c1a0edd434b566676ee06d96ef66' }
  'win32/en-CA' { $checksum = '5f26631fabf3f9318ba3d8f3b702aabbd5a892b9057f07407588b52c0dc88c99' }
  'win32/en-GB' { $checksum = '16be55880a8fce7f4411c8ccded00a1bd1fad078f08d3ec780a2e9469ebb2ae9' }
  'win32/en-US' { $checksum = '89edcd8727a61dfec3754fb12f20f10a8787c5e706e3e73cfc1809704f155917' }
  'win32/es-AR' { $checksum = '855299378113ecc20d2a2a0658efc517ade3ea9c479990c321b8dddeb04f3bf4' }
  'win32/es-ES' { $checksum = '982055fcc8f78ada6c43cead5092c256fdf5e9525eddc29de06488c2a4952e5f' }
  'win32/es-MX' { $checksum = '38d53e28862c966c36e3358d39cc0860a7a4c6d7a447ab4c45f2dccb00f5cafd' }
  'win32/et'    { $checksum = '1902d2bf782aa2988ea16801a3ec3270a3a65463332812af9505261e511e89e4' }
  'win32/eu'    { $checksum = '60c5dff0215db89f8912ed72f3c3f657a8ef86974d4b970518475b85dc4e772d' }
  'win32/fi'    { $checksum = 'ae70eae3b1182fedecf7e692ffc16813fd0899c495fbff43fe39f23066887927' }
  'win32/fr'    { $checksum = '7a342c058d6361f91498419496ce685fae1ccfa899eb3d37ab581f219ed33122' }
  'win32/fy-NL' { $checksum = '0266979a0e8a3fb86135296a65ec4209964d556d280c4c96043883b916a7c862' }
  'win32/ga-IE' { $checksum = 'caae1fc6a8184c4c2d5bf7182791e940992c34ed09bad61814ab1bbba029a1e4' }
  'win32/gd'    { $checksum = '6d1a89b436ce6032c085c5069c7df672c09bfd4df72463f062f980ada8ccb35c' }
  'win32/gl'    { $checksum = '94dbe08b490049d649b167ca0bbe32001e7556695fc567650803a7855cae2ca0' }
  'win32/he'    { $checksum = '5ca1e97b764240ae984e3803724b8f40f8d60e7f2a28cd89e52e636ffae0e8c2' }
  'win32/hr'    { $checksum = '4f5d0a262703e222e43017f72455a382b6edc6d12d3589415dbb451031189791' }
  'win32/hsb'   { $checksum = 'd11ec1981b74bc88b3b655bc0292c6ec5e1ef3593da34f81fdee7169201671e2' }
  'win32/hu'    { $checksum = '7b3f878b59de68d1f17a7f1e676cd5f3a8904609bc9938675735e5af94fbd8c1' }
  'win32/hy-AM' { $checksum = 'e1a1b905936eb335a775dccca7646c04517a85dbe0677705e2cec1b32fe1c231' }
  'win32/id'    { $checksum = '242231650327a0dd53ffb2741bd289c746161c3bcbd152c740ad567e6fc7d008' }
  'win32/is'    { $checksum = 'f90635548747bf5abef2d12a0f0717a069f361e04c8d0fd7133359a4d59ce5dc' }
  'win32/it'    { $checksum = '95bfc7eeb5f77fdc13f5d81ebe36a889a925fa90e9b490d1feb1229bb3c7ceb1' }
  'win32/ja'    { $checksum = 'b93af79dea5f288b2c66e10dc5331b470a01b8240bba7e9a219ea43d549e106a' }
  'win32/ka'    { $checksum = 'ae726ba716902b2db94637c46acd4f7f456fc7aa322d1da3d95d97363611ec73' }
  'win32/kab'   { $checksum = '709a56f267ce83a7cc85137984be50deaaf004d4afe374efd46dbdc76448f795' }
  'win32/kk'    { $checksum = '53c5f6f9582f67604fb2a22fd2aeecc6a3a4bafb314851f4cdb0fae3ed09eef3' }
  'win32/ko'    { $checksum = '44b1a9cec2f8b5aac43e2f1c54b8acda6655ded11412e5b6ff7d892274711485' }
  'win32/lt'    { $checksum = '5697ceb428739761361d1b8965ffb52cb7f7008af4e36166416d207230157540' }
  'win32/lv'    { $checksum = 'd9113829d2182f6d71898bdb6d984e99458474f45e8d3feed19a13528a038555' }
  'win32/ms'    { $checksum = 'ab094e2b940cf13159a4359381cd690caf196393c43c28b094207f39145306c4' }
  'win32/nb-NO' { $checksum = '13b35c70d5614b20676588561ab88cabd280f935730550dc9653e41ff499c8c4' }
  'win32/nl'    { $checksum = 'f7590e441d351e73cb6d9204b83cdeb9a2988bdeb3dd3eaa631314033a050558' }
  'win32/nn-NO' { $checksum = 'a3b502d7c66934a63cd6adb4e7c2b60d75d85e68aed36211fa8f19a04a55663a' }
  'win32/pa-IN' { $checksum = '22d092243d559a106c2a00916f85e691a09623845d2489a7adcb3b83d40bb990' }
  'win32/pl'    { $checksum = '43add0d83bc0326a3535f5d58009146312a7517d7d78f0963c723dd5a76900cd' }
  'win32/pt-BR' { $checksum = 'f0bc25540913391d7430c9d81556228783555af318f5185e03a1c52a6516177a' }
  'win32/pt-PT' { $checksum = 'efc82805f1da9c81cf806a41c81612d290da6b578bd65225952c7eb69b65e934' }
  'win32/rm'    { $checksum = '2b649f629671cb6abd5f853e10bfd05f79b2093a7e085688b2b662bdb30355a9' }
  'win32/ro'    { $checksum = 'cfb53eb03f614b4e9b04cad26baef2b3a81473a89ba26458bcb9326b75067ac0' }
  'win32/ru'    { $checksum = '2a76fbc9201d7f76cab4cf5b1e6fd38bc698489280f10682bac81e5ed09046df' }
  'win32/sk'    { $checksum = '83518b416ad885d8e23ac04d33a57428231a87473c1a0cfa63c4b99d4d4a6995' }
  'win32/sl'    { $checksum = '6954d3068b06e5cee4fa271a429f812e9cf20b49a4a09360fb2c3800b9fba18c' }
  'win32/sq'    { $checksum = 'f78800244bbc4a0f0850428edd28883d76109300ac474f7ecfd83bcb06a648b1' }
  'win32/sr'    { $checksum = '12a728f1a559509e0e40aba1163454ec74311cb61cc71c70c107c57c80852bd4' }
  'win32/sv-SE' { $checksum = '3b506793fedb2d71c1f9c06b8f7454f8a5393cfe57ce9c11c4eff44afee4aeb7' }
  'win32/th'    { $checksum = 'ee2a4580c09d4b72b456d1a05d1dcce56be60fba572af0b97ff66d4df4f21978' }
  'win32/tr'    { $checksum = 'bb27e4c1a5e7e66956c919fe0016666edac30b50a6d10d566b8d146f20e9f96f' }
  'win32/uk'    { $checksum = '6320a912d81246263edf830217b33d87740944f527cda44c8128ec309ffd11bb' }
  'win32/uz'    { $checksum = 'fd44223edf52cbcd66490e1abc3b0617c89757a6102dc727837d808cef2ef019' }
  'win32/vi'    { $checksum = 'bf458fa55608d0ee8747bc319bc742ada45fa6422708427568c047a2f18db47b' }
  'win32/zh-CN' { $checksum = 'edc187115d44b10d5ce4c30388581ac656723b50608fdae874b5878fd4c3a21a' }
  'win32/zh-TW' { $checksum = 'f155663d6053605cf93c129a716efccb45c6e4cc568ee3df7ede763dc73eb652' }
  'win64/af'    { $checksum = '9debc96311a26349e0c3426cd0b025986475232f57f26195e7b112d9437c2a77' }
  'win64/ar'    { $checksum = 'dcf396d51bb0f0c7d9ce682363f37e53aa7e58f5a720b0e54ea1ba87110c8889' }
  'win64/ast'   { $checksum = '267c8cbbd7e26373e22e0c4dbff94b1c6c8df7cda84b20c5ef5850469496ab0b' }
  'win64/be'    { $checksum = '44db16f576c7d257b860fb30994f74e91acea6df831614524dfead21df7c9e20' }
  'win64/bg'    { $checksum = 'a7b706013e462148a11927c4950ddc756a7321096a59a621dc13f9042b8b95db' }
  'win64/br'    { $checksum = '89ea144ae8238dc284474192d8fb270702ef1bc6048ebbc50ee96a48390113a7' }
  'win64/ca'    { $checksum = '7a02ff93c12bda0cc7c06c895bcf023deb298db81560916ce509ce1a526c4dc7' }
  'win64/cak'   { $checksum = '4698a9c8fc9e9fbffc9c7dd08fc1eb6ba37ec56d59968a272b1cb5237ca4cf91' }
  'win64/cs'    { $checksum = '8ccd478ba1b61cb86ffec8ea8ece0cbe19f4757f6316402b2b1cf50a5af6fc7e' }
  'win64/cy'    { $checksum = '4f7287b0bcad85ef168afc704426c480be5bfd82051e9f2b32c8bdc5ae5dd2e9' }
  'win64/da'    { $checksum = '4fbd4888fb5e465211452abb0b06867c6c14c9f62c377e5b753d34c9d779ad0f' }
  'win64/de'    { $checksum = '7ea9e18619ade9ed997903c696ffaf37ce131c5cc0d3933f7ac2caba428a9624' }
  'win64/dsb'   { $checksum = '9c9d889e6adfe8eea332b3ebd50e74a249eb435c347d317b1dcb0ef2b4d5d17f' }
  'win64/el'    { $checksum = 'a8c3b19d9b848c65ad84c2e42e49fae25d36babb8a6717847a170357fc8bee44' }
  'win64/en-CA' { $checksum = '4160ea97f46b370f8e74db80f053aa756868c1c7be28e561b0dd6d2870368a55' }
  'win64/en-GB' { $checksum = 'bddfaeacafaa1d59df0c26ab107f54e22f98eb90f66ef608d26242cdea2f7e35' }
  'win64/en-US' { $checksum = 'c6638ed0f5bcbc9d1ba7bf90b4d69916b681082db7114f02851c4b5e9a984ed8' }
  'win64/es-AR' { $checksum = '0121c55de523e3c0534c37180aa44f176cc8aa84b1f7297c170a4347e33cf01c' }
  'win64/es-ES' { $checksum = '803e82d9312833aff621715b63e28151ed8252969a06765f435eb305a34d0d0f' }
  'win64/es-MX' { $checksum = 'afe6f9f0093b3318d062160a9efef3dbad0feb79f67988027109918a14d8d72a' }
  'win64/et'    { $checksum = '8a70d819daab6fc0be2c3d74845a3e7d17e57a00e6bf032fa1c2fdb27f6d0205' }
  'win64/eu'    { $checksum = '9ee5fa5a29d70c307f5af61b3604902d9335fe7f549fafb0cac8b7360e142375' }
  'win64/fi'    { $checksum = '78ea549d1a8c0c7c4ca68eb9059562203d8bd8f374785f9ef2f433166d4324a7' }
  'win64/fr'    { $checksum = '01fff26a899a784bf1a1ef3c025bdd11c53b98f9605c45d7720bc9fab93151c3' }
  'win64/fy-NL' { $checksum = '37cfb9d2d1160ff14c6f4659d04193afb26a564975be31edc1d1b9b88a95f1fb' }
  'win64/ga-IE' { $checksum = 'bc3d708220736d73ac8c3cbcb7139aa982a9a393a0e30b022e0a6a73b604adb5' }
  'win64/gd'    { $checksum = '704438484f966a0947c217ce7fd0a9344b594a036e19611456736083f200c48c' }
  'win64/gl'    { $checksum = 'f12b202f227a43b801bccaab7b05c1af37a192961d52481e3f7fad7a4a99b161' }
  'win64/he'    { $checksum = '34f0432680e89113d62a8af475ef4297a765c1e9f853e9499f6b1acd77bd5ddb' }
  'win64/hr'    { $checksum = '7a6097f033f20ded90d3fc7b22bbbbb72df435bf9d56d1e7ad439c0f8b2eba7b' }
  'win64/hsb'   { $checksum = '5cc999ae4cc121dfe147dd428ea0e89bc9c8cea7671b0cf8183280970bd2a709' }
  'win64/hu'    { $checksum = 'a27e3d3fbd6d2f1ec41a7589d21dc7bababd13e795f97c0b272df14302004542' }
  'win64/hy-AM' { $checksum = '76254189f409cc12ced04d96de96db63686f10ed3af273f3bb410a0abf96a693' }
  'win64/id'    { $checksum = 'd48e68eaf1650fd1084d2e0f86e745b680454c3322bd97dd94db7516fb0f8af0' }
  'win64/is'    { $checksum = '5c908e380c03dd5ae265ac0d075fac9bf689db70e6506b7d9f7f8aad9bb41932' }
  'win64/it'    { $checksum = 'fe7e7c5879b0f60ec6f90d8f03e3d5f684c104dc2e0a633b3efdef58313bc60c' }
  'win64/ja'    { $checksum = '33abaccfc3f6f14bd4303523e5a0dad62b593922e5206a04ba098612bb2496b0' }
  'win64/ka'    { $checksum = '7632d0b2ea14eb5ef3ab244792b61139e0911d29b61a37d9874dc8ddaf89b0aa' }
  'win64/kab'   { $checksum = 'c0a0e125c21e13d7234842320318b54e8fb3017d494f375ee1ba4f6f7d90fa95' }
  'win64/kk'    { $checksum = 'cad18904ed04073942a7735cf448adcf49beb7b3c618e4d72c6a14682d878f65' }
  'win64/ko'    { $checksum = 'ea52d8e31bfdc6ba6a1a1e41303b899ec1574364b979e15e6e9c05458e9c61e9' }
  'win64/lt'    { $checksum = 'e7b470f4e86770d9bc8806a65664fc2e2ce047f6b092ac9c8d7291d700a2febf' }
  'win64/lv'    { $checksum = 'fcca0f19d8465cad9dd7a895d98d4cf721e3dee9239e2df8f12ecf37bd7ab115' }
  'win64/ms'    { $checksum = '6f2a97733a1d15b2c20e7da1513d1e1379ed9502223e032a666dee2d51ab4ca1' }
  'win64/nb-NO' { $checksum = '7a49c57b621a0ee1c08498dbc461e8205db33d1d0a99c73e666eb9518d1e0df1' }
  'win64/nl'    { $checksum = 'f3f3f5b4c4c60a313c9d9d8f0b998f49d1a0ca4adc8a0bdcd995a6a323106b88' }
  'win64/nn-NO' { $checksum = '1a41a4e4a45470c2c83714bfab9aaa015689501611a51d61cffae311fd88d993' }
  'win64/pa-IN' { $checksum = '4a184aaf12cf2ecde99239634ff96676d79cb8aea36dd7a5dd0866403efc3db3' }
  'win64/pl'    { $checksum = 'd2b14b5470f7aeceac5a8a3da8affa3c831c83d270890ce1704dbc87d3474304' }
  'win64/pt-BR' { $checksum = '12ce5422bdeecfb6ee4984223dac21e32ea286c9b052ada4675799dc388c4eb8' }
  'win64/pt-PT' { $checksum = 'bb0709997cb78055e2fd97cbbad21c9baca2c005e31c9b5c96db73ac5f7318d1' }
  'win64/rm'    { $checksum = '357358af25fedeab6a042a402e1da88ce52e16fd80a8548fdf0264d7d988786c' }
  'win64/ro'    { $checksum = 'cd6d6a2a590488225af85e870ec43c45554dfd99f217fe8083e02743637564ee' }
  'win64/ru'    { $checksum = '716d4512980a71d3c6300ee9cd19039bf49a9fa08bcbc39c4927dad0ffd6860c' }
  'win64/sk'    { $checksum = '0adf20c52649cf565be97a64bba084b9f6f6c00e674774ac34972b535a0e5473' }
  'win64/sl'    { $checksum = '4df2434c0c808564a91edb3b2479f2cbf231e7d09db6733731a46226bfbfb62a' }
  'win64/sq'    { $checksum = '7f517aa35cf7bff9b8d85f87bfc676e3854b2a746be975999585b281e68a7cc3' }
  'win64/sr'    { $checksum = 'b1caaf3ec8bf1f7ef75356c019879f59ec96ad9c9fe47804f6e88272ba48e90f' }
  'win64/sv-SE' { $checksum = 'd9bdc98f0127342f63df10b78f8e6914cf39fd28c70e2f35e9d053ab82ed6370' }
  'win64/th'    { $checksum = '685611b41d8185b2d6b3cc5571928064b4d65b40b5560a2dc5c6dcf15a43690a' }
  'win64/tr'    { $checksum = 'f1341281e9170347e27f634922c899c21614f43f12f0a6abd9a2bbc7c66873cb' }
  'win64/uk'    { $checksum = '725cb7eca89942df4888aaf08597782d50185fbb6133790065fcb7767a5779ae' }
  'win64/uz'    { $checksum = '1adfdfe2ecc534b39a957c4cf45c64cb44d6deb2608a79ca19b21e4e935a8768' }
  'win64/vi'    { $checksum = '0e6dbb8cfde3bccdf13144a6cdf93ae8604fa324011bb927d922fc3a5f449bbd' }
  'win64/zh-CN' { $checksum = 'dc8a807881285d3abedcac48d2600faba63b640246e2593611e9137faf60297a' }
  'win64/zh-TW' { $checksum = '61bc4d2ad3b82f8dfc3e5cb60cf918328b7a2359fa3c8af95d17dd0989c888d2' }
  default       { throw "No Thunderbird $version installer found for '$arch/$language'." }
}
# </checksums>

$url = "$baseUrl/$arch/$language/Thunderbird%20Setup%20$version.exe"

Install-ChocolateyPackage -PackageName $env:ChocolateyPackageName -FileType 'exe' -Url $url `
                          -Checksum $checksum -ChecksumType 'sha256' -SilentArgs '-ms' -ValidExitCodes @(0)
