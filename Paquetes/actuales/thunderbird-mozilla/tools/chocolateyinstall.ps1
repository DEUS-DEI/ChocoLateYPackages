$ErrorActionPreference = 'Stop'

# Fail instead of reporting a successful install that did nothing
if ([System.Environment]::OSVersion.Version -lt [version]'10.0') {
  throw 'Thunderbird requires Windows 10 or newer.'
}

$version = '162.0b3'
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
  'win32/af'    { $checksum = '5976cd707c1a3ba46d6eb2ac65557fdc60e45353918cc8b51bf275c00fc465d1' }
  'win32/ar'    { $checksum = 'df4108a92a6d907411a782b548e37a51735ce9cc7f84e9431ce746b3a6b1ffaa' }
  'win32/ast'   { $checksum = 'cebdafc65b7a34237cca0387e09f2e1d992fc6e3da581812ceadb5d161d21b33' }
  'win32/be'    { $checksum = 'c11c3f8564b16eb7a29de20865084029b6c9d1407861b80aaff8c0b1b8679248' }
  'win32/bg'    { $checksum = '542317faa0266a2e994ddfcd277948b5a05dff4b27d4e4413dc8bb88be4ba21d' }
  'win32/br'    { $checksum = '55fbe6c745d914db46ca3929c0468ee338c28b059193977240694d003cef7d44' }
  'win32/ca'    { $checksum = '75a9db53e9a9a9506df6ecbb1171de64f510345b97f41c002692aa8fc6a01e1a' }
  'win32/cak'   { $checksum = '33161a4ac59e32e42099ba11b0a1dcf5526f297528cabc11cd71e3175a142314' }
  'win32/cs'    { $checksum = 'f307b6c51dffaf6b88cf5e0873a2ab6448c3210d0ccf886e4af0412ef998a63c' }
  'win32/cy'    { $checksum = '0d611b02d8a0fd65b86693904f500ef101694934e6e8b0bc28aaee34d3d46eaf' }
  'win32/da'    { $checksum = 'a07c9bcac8e386b785d51799f8f3624789dd0181f3df06e68b058bf0adc7eb07' }
  'win32/de'    { $checksum = '54c4fed38cb4db53466ae5ce97e3b81cd9083937d53ca08a2711067426575343' }
  'win32/dsb'   { $checksum = 'bf8f53c8dc67b2bfc7078e36e68bbff1dd741b97baf153c8c747bf43ffe30cf2' }
  'win32/el'    { $checksum = 'b68f002712351e5625f304316e69c44e447a9a3435ac3ae7338fb5419419eb54' }
  'win32/en-CA' { $checksum = '1353c51b7a28bdb471bdb1647da742ee1202d690705a48565d28d074080bbe40' }
  'win32/en-GB' { $checksum = '483b7a93130ebaa8afccd8680ebe797dd49207542eb2b996eb07c669161e226e' }
  'win32/en-US' { $checksum = '554169374f7c436346b173ec7a97c2513a8ea4f072f943cc571794f08ec7188b' }
  'win32/es-AR' { $checksum = 'd63eadb321ce3ab10d977d77e38c5ae72f4d755d047e4477d7cb1611872da85c' }
  'win32/es-ES' { $checksum = 'dd61ccc8f2c5c06863f6e13dbe8006b4e9ae8390ce812ad901f768172d7be8d3' }
  'win32/es-MX' { $checksum = 'e758e7ae0c11eb24ef6bd06e0f10c7c9cd01cba7666cd06ea9a4fb93b4808469' }
  'win32/et'    { $checksum = 'cd77c80f7d3328c379877267861c806f16602e29ceeaabeca92a02ee695d61dd' }
  'win32/eu'    { $checksum = '92e1010dbbe852389c1c1226506e734fa7b3bdf285d68b4a8ae1ae4d79de9089' }
  'win32/fi'    { $checksum = 'd7344f8a28fc909af1b3debeb3847930fc6c3b56863f895edf8fea6cd38e7ef9' }
  'win32/fr'    { $checksum = '2b3a6602473e66d8278a97620f3169192a79a09e5e8092faa2693848f7fab77f' }
  'win32/fy-NL' { $checksum = '2d063de895d6aefbce43423acc3950bf43814f5ba4e6ed4ab0dc012af4d768d9' }
  'win32/ga-IE' { $checksum = 'eab50ef875e835cb51a3dcf5b5604b4deab69a14c3ef9d5480d51db90dac6d7c' }
  'win32/gd'    { $checksum = 'bbdb3faf53eb8c6b3e48e328e2766c42655ce4b928e57bdda53135aebffe6310' }
  'win32/gl'    { $checksum = '81410c7e838807307ea71003871ddc4712852d04029186da8e5df0dd22f16d1f' }
  'win32/he'    { $checksum = '97271cd5479b8089251e8fc60d012dbd611a6a5bdcc0736c733cefff63547546' }
  'win32/hr'    { $checksum = 'dec5957ccdb8024599ef5f29d47db401fc835f338cb23346668167843fb50fd2' }
  'win32/hsb'   { $checksum = '28737691d9fa5ada0c8b87d1db1d4bb8f9f19dc3963fa6341d9b8d7a90ceef2b' }
  'win32/hu'    { $checksum = '4209baf9c52b55aab7c84eeb0b8a9795bb9611920b4fab76da4ccd6c9ee057a7' }
  'win32/hy-AM' { $checksum = 'bb5938daefc1d766bf2c1f4de923171856ddb6ea36a8b0a42e074b61af4eeb64' }
  'win32/id'    { $checksum = '894cfff3e86902c037ecc5b5ba7723c6ae38f0cc5cfb276c431b79d1c24a0d95' }
  'win32/is'    { $checksum = '132a0708faf157d82c1bc8a17f047798bc1365b005646f008023e62f00d3ddd2' }
  'win32/it'    { $checksum = '434f1c3d8a53579900e21a35e6e32a80381bda1a0154680cf9ddc6e18fae8506' }
  'win32/ja'    { $checksum = 'aa3fd24e424988bfffb3e18a1c14b6d2f54055a7150cf7a2c249bcb00a7b5f55' }
  'win32/ka'    { $checksum = '5fb50a036e81a33b223227e611c839120c306c4796b78de484a402bf914169a2' }
  'win32/kab'   { $checksum = 'b44e7dedd5dd28c464484165d966ded103a3799a265d7fb009bbcb17f59ac3d1' }
  'win32/kk'    { $checksum = 'd1fda4d3e799e40e698af95cf02d71dfa5450fd38045cb3a36b913c2caccdc52' }
  'win32/ko'    { $checksum = '308e096d249bf09ee037a73a3849a98d38a70cb2b623df6d7ae33b45f69586b8' }
  'win32/lt'    { $checksum = 'fdf84401a87d0502c5527f2920009318277e8bff7fbb91af55b9646931913d4f' }
  'win32/lv'    { $checksum = '1fa8eb5878dbd5fd78fa2690cbaffcb3f8db2f99bb78c84013a2ced66bb7f889' }
  'win32/ms'    { $checksum = '9deb40df160a8c5333954b3b21dc5db6f910cf6f213d1889a060a344ef2133b8' }
  'win32/nb-NO' { $checksum = 'afb07c2c6b148dd6d661c73e659ab114df0826045a21712297f7f14f31db5604' }
  'win32/nl'    { $checksum = '12fff5c1208471be1dd4e15f062c2fbd2e9a2704e810f2c055c2998c42ba4e91' }
  'win32/nn-NO' { $checksum = '83ffea436593c1f1f85d27806099e8b53a6b2357075c707d433152454d194256' }
  'win32/pa-IN' { $checksum = 'd5ff952a986c04266f4f7cf73eb1af71dca07215614554b00f7ee392fd85da2a' }
  'win32/pl'    { $checksum = '049466f2181b52498d6aad433d1253550459415b5d379b3e701d880e3166f608' }
  'win32/pt-BR' { $checksum = 'aa20676af2bf61084ca273d6e571ef0b1d99fa5f4fee8391c85d367881ed0145' }
  'win32/pt-PT' { $checksum = '813581f49a6f2bd055e086a17b0a0c50b29ada3d7374ca2f17fd6bf62e0a0fea' }
  'win32/rm'    { $checksum = '03fe3a6190b507ae4a2030643c14e3116af09b525eca4cb162bb93fea7f560fd' }
  'win32/ro'    { $checksum = '975aae724779cc20a15aecd8860b8e1f16fd4f5442d885439d2afd90d5a11b08' }
  'win32/ru'    { $checksum = '730180a017b2fba797728deb74b518d386a73fc9e0ca4bef4f23cc689ee8dd7e' }
  'win32/sk'    { $checksum = '5f48ed74f0015bc8e2d8e5369a8e95a8f89f36d892d328e1f13fa03320aa678a' }
  'win32/sl'    { $checksum = 'ecf6dfb5caaa10861dfc01e1e8ee1de6760b92e6f2e19b0a813ff955f8404193' }
  'win32/sq'    { $checksum = '8ca59f040c457682678e0bb7a423449f14264f2b92bdd4a6ecc91099764c671c' }
  'win32/sr'    { $checksum = 'f29edf3f03e1d194536d87c898b744439fb8baa22b5b429e033158346d141768' }
  'win32/sv-SE' { $checksum = '8095bd69506d17d93eeca65572bcb3f6c5f5ec39aabd144810b53437e4cfcd8d' }
  'win32/th'    { $checksum = 'b9aa4ce461c125296d285726bda4ea23b0e095ab00245e21e28ab9d7685f3682' }
  'win32/tr'    { $checksum = '4a79ed6ffeb5abc5402ddbacda258d7b3bdc4d5790902b4589a123d8d5fc28ff' }
  'win32/uk'    { $checksum = '3bc4655992caf0777bf9c451b4fff3ad1e243fd9a38c838afb790985d2ae9d25' }
  'win32/uz'    { $checksum = 'ee823d4718ca9912df8ffe7d5edeca6d3eb98bcebe4cb28d98e261f11cb10056' }
  'win32/vi'    { $checksum = 'a756b9a8a050e6886f6a41b26293cb3a45e82f5470bc16deced8c58ccfb63d5c' }
  'win32/zh-CN' { $checksum = '94770cf06c8406e4eb977e0eef9c7ce43ff53ac916a3567c14e0fdf735dfc18f' }
  'win32/zh-TW' { $checksum = '2e6c8265fd1fc6b567c996acaa81ef89190f7aedf0f5b2f4520ad72dc61adcb5' }
  'win64/af'    { $checksum = 'aa24d0186881f6281fe2ba93f383a318884a9011ecee08b90536eba2f7a80ef0' }
  'win64/ar'    { $checksum = 'ee6b33f25f866ee3b5b767c2bc910b6e7c5d53e71fcbfcaad9b9f80daa8def29' }
  'win64/ast'   { $checksum = '1fb36d72bc17a61d024fd159531890b4ee32e48165bb246c0486f44ea373f41c' }
  'win64/be'    { $checksum = 'db5597e7d731de65ddb5df2846455b94ec799ac441b1756e98bebac8b568669d' }
  'win64/bg'    { $checksum = 'e33fe42b98a804574fddc6d07f50fee1d7ffaa505adbf3db2aecea05c6dc712a' }
  'win64/br'    { $checksum = 'ec4d98f627b54adbf20f48442356bef87584c2a639a3e33a1fdaa30e627b8074' }
  'win64/ca'    { $checksum = '5972d5597cc4c70a76559b06af26d2c4ffa78bface6b6bbb68aaba1e47ccdc01' }
  'win64/cak'   { $checksum = '03a4f20ccf5553f5d62bd19ab39cf5ceb1ccc73307e590aaa7be512ea42b978f' }
  'win64/cs'    { $checksum = '601efec1ec1bee56285a1ed5d44beb5004836793eab8113fc28ea85656777195' }
  'win64/cy'    { $checksum = 'b8babfa990277d8ee30d63c758d0f793ea9e8142e1f5976cdbfb3dd1409a1ec4' }
  'win64/da'    { $checksum = '21d59d72ace719e01a3da837c529ea46ef8b0fca63137afbc8f11561e2c36772' }
  'win64/de'    { $checksum = 'd0ca545361479c6741a9e485f236b001c7bf1e49a8c7c9590548b4b8f282086b' }
  'win64/dsb'   { $checksum = '38201e8c59bf37303a550c96dc670591f9283266d66f586ac0b93df9751ae3df' }
  'win64/el'    { $checksum = '70f7958ca31484012261eb7a655387fb9b79ac53a20dd43881ed79f62a3e57e7' }
  'win64/en-CA' { $checksum = '46f490b7347b6f37eee3e0b636c11d81683ade302a94391cc0fd9591447edaab' }
  'win64/en-GB' { $checksum = '618f9b8d8840c84bb86535637d6b569debceca17111144b10e6dc6d4ecb21b0c' }
  'win64/en-US' { $checksum = '66fcfc2773f1a5f41a672c13eeeea1116eb0d456589713d31bf858713b60f925' }
  'win64/es-AR' { $checksum = '2f1d3f4f800f469d9a9510e488efa1acc99ac28c1d536e7e261c31b661d58d36' }
  'win64/es-ES' { $checksum = '5fde05b3e284e482482dc2dc96f26c8c4a082b632c518948a43abe10163894be' }
  'win64/es-MX' { $checksum = '2f72c0a88398444d7445451c781c6d2e2e5ad6cf2899a0839f32dee3739568d9' }
  'win64/et'    { $checksum = '1c77e98319d2732848f39c61b63183a139e868eeaabe671d7c41f392b7f224e0' }
  'win64/eu'    { $checksum = '19e81c8a0bd2ed7145cf3b58313588b6c9b7e03dce2c61640b77678bdf85d028' }
  'win64/fi'    { $checksum = 'fc8678e229470ab904de70cb481288eeda76cf293e37275bee9fd7c58122aec5' }
  'win64/fr'    { $checksum = 'baf63493df464d2e3e09e46697e06166b0ac9f4ee9294de5784c99c72f1143b4' }
  'win64/fy-NL' { $checksum = '33fa3a5596e8064ef27b92130522147ebc87fa909c88f51898ff7d0f4e7f831b' }
  'win64/ga-IE' { $checksum = '9b7e2531a0483e8a2730dc311074c46deb9c82f50317dd0e9ec8c7361f9f53ea' }
  'win64/gd'    { $checksum = '87fff05e2de99ba7da22696226c5ef63f560f832cc0dc7d6de6201d867d11059' }
  'win64/gl'    { $checksum = '036c0856d5828788540a0d1fc26932bbcaf139377cb2e17257cd0e0f91367dfd' }
  'win64/he'    { $checksum = '3750b9572a8ffe23db9bcb392926fea140370c69b560085971b475ad06179df4' }
  'win64/hr'    { $checksum = '870d3b67657327debad38a272ae03fb6bf05df396de0e8714510676f642f9651' }
  'win64/hsb'   { $checksum = '38ae3dd95b71f4f6e61b5e19b81e7612165bf9f94afc18841609f8cc2973b246' }
  'win64/hu'    { $checksum = 'cd6705c5dd7fb7dbd4e98eadba3b182d0c1d99d849e62eb255cdae958911f690' }
  'win64/hy-AM' { $checksum = '43371eba2a1042d8072d8f14d37f8b8d4911d40204692d57749e468657fb82b2' }
  'win64/id'    { $checksum = 'ab44f444e6352edf5906e2e366ab6f9922c7aef4083d9bb45a9cd25783918438' }
  'win64/is'    { $checksum = 'ef8a384193cad05c2284bfdc09e88940c3517228ff5a5a8db9c056b777c25ef9' }
  'win64/it'    { $checksum = '6f2007f5fc8c9ef56ce470dfa8170f3fbb81f8891032daacecb84525bac9025a' }
  'win64/ja'    { $checksum = 'bb4efb400c259fbac50b473d12226479819e3daaec6c3dbd934721d1caab541a' }
  'win64/ka'    { $checksum = '15fc93884bac0c4a1f1babca657a4631af30e987f4daaff96af4b4a8fbe0b9ec' }
  'win64/kab'   { $checksum = '0d6a478a96bcc8347020e2b6ebf5d5ee758bc4c21408a6096abe15e129b922fa' }
  'win64/kk'    { $checksum = '6f7da84fc7860f7992d603a114b8aa36a152a0cc04bc449ebedf0bd9ee110481' }
  'win64/ko'    { $checksum = '1b8545728407882a88ea7bcf03d8bf25ff68ce75cd3f0b943d4af86b12b6ea8c' }
  'win64/lt'    { $checksum = '6da62b8bedbaa87fd8730fdb17b53840a8e4dab88c0c7be680f2ada8b3044817' }
  'win64/lv'    { $checksum = '49afab72aa1497791ce6ac66030228cef29e1add09402a3c7e01a37e28600fdc' }
  'win64/ms'    { $checksum = '1e05f5b5483f88fc7d1b3e227a4034c08056e975d75f2221d5f758542ae6a71d' }
  'win64/nb-NO' { $checksum = '6c2a7c2ff4f2ba181d361be4c617de63469c4c2123dbd174f85af0191d065a83' }
  'win64/nl'    { $checksum = '74c545d65dca6ccbf5ccd2873a1d56632be7f013cfaff60b97ae3f116027f582' }
  'win64/nn-NO' { $checksum = 'd5c2b6b81b09fc493a5d49eef5ce8f06fe99b1ec39f254d584d2e80897700f7c' }
  'win64/pa-IN' { $checksum = '9b772179a8f18418b13a998ebcfdd6ee3c2a86de0d92798f2fbf70fad2676ee1' }
  'win64/pl'    { $checksum = 'f9be8dc58e078211ac366cb290852003c64e1cfa65a77ffd51cb19db2762f5fc' }
  'win64/pt-BR' { $checksum = '2bd59db37bcd065b83430c2740ec787858d62a9740d2c9bb5bf9e995c6e73ad9' }
  'win64/pt-PT' { $checksum = 'c6b8c5604b3230b2d61bc0d20daf36a96aa3ab1a8fde73a488c87195468febf9' }
  'win64/rm'    { $checksum = '913ef62cc167107e2320225de48ec6a0a2f790f931ad19794c149cbae0a85af2' }
  'win64/ro'    { $checksum = '41bb857d9881185884b99260cbc4de6bf60c59cd14feeddaf15eedda905293f2' }
  'win64/ru'    { $checksum = '72ff4a96b547a84500df6cfd3dbdb8ba195bee65c31172d3418ea4870af6e3ef' }
  'win64/sk'    { $checksum = '85302922fda1a5114815d54eac2815df7e3a5e2c4c449c92187239cbb04bd99f' }
  'win64/sl'    { $checksum = 'c88975eef805ee655fb49133d4c5b85582e250dd074e9255933259a72e409fb1' }
  'win64/sq'    { $checksum = '6414fbfe60d744d4ef906eadf836ba29dbe690269e2afad67b7ba1bcc3273381' }
  'win64/sr'    { $checksum = 'ea57809633c515bb06a9caf4f4463d93f3f6aa85301312855300aa5f4b09a639' }
  'win64/sv-SE' { $checksum = 'c2f6fb7c55075a1123869e26f0bd2afd36e422386721aa8731f1169dcd7dd5c1' }
  'win64/th'    { $checksum = 'abd80b72004596be176033ab3c50d7ad7aee5392692e7cc711dc99b3afa38c18' }
  'win64/tr'    { $checksum = 'bec2fe826c973d0c503fd3e7f709ba712b10eacb68c8855c62598fbe8115df27' }
  'win64/uk'    { $checksum = '1bf88b0fabe176ca339dc8980949369c9f8a2ef4ba4f0f1771a89bd923aea1e2' }
  'win64/uz'    { $checksum = '817732b9521437c866d61752c9f35e39537246dfefd4b25f9e4b43c339091814' }
  'win64/vi'    { $checksum = '05b49db947f334b9599ed471a8544f6f857158ce113dbfad57c4a02cfeb0d8b6' }
  'win64/zh-CN' { $checksum = 'abe0f84d278a351acfaf7b5add142cbd338fcfa291c533aa8c1b9e5ca3e969f5' }
  'win64/zh-TW' { $checksum = '0ea884d64d9b5fde4ea0742f40bfc4767de27ebd202ce56e7f0c77adc418adc0' }
  default       { throw "No Thunderbird $version installer found for '$arch/$language'." }
}
# </checksums>

$url = "$baseUrl/$arch/$language/Thunderbird%20Setup%20$version.exe"

Install-ChocolateyPackage -PackageName $env:ChocolateyPackageName -FileType 'exe' -Url $url `
                          -Checksum $checksum -ChecksumType 'sha256' -SilentArgs '-ms' -ValidExitCodes @(0)
