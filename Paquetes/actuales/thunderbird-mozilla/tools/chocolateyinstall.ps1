$ErrorActionPreference = 'Stop'

# Fail instead of reporting a successful install that did nothing
if ([System.Environment]::OSVersion.Version -lt [version]'10.0') {
  throw 'Thunderbird requires Windows 10 or newer.'
}

$version = '162.0b4'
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
  'win32/af'    { $checksum = '50f76ae515d3512475ff04f9aff0afdc958e10388e91eef0d7fed6f093a9bde4' }
  'win32/ar'    { $checksum = '66eb30994020f52c80a59d38a6c658d20e0dfc8ba87ce6929d04ef66f2cc65e2' }
  'win32/ast'   { $checksum = '6902e7e0c23f39c82c22f7f150b5e4c2fddb1b4a46b409da243702067cef1712' }
  'win32/be'    { $checksum = '31063cc706f3cde1e82288141f5f1fe6100c92f3d4a1f83a536c0681bd3d8abe' }
  'win32/bg'    { $checksum = 'de74aa70e9d631f13b908d2f10959f04b2e9f4eecf32bbcc9c358fc70a53e25b' }
  'win32/br'    { $checksum = '5a368d7af4ef1390ac6b61de7bd89a33c16a02d4262f40505eadebe5e1755960' }
  'win32/ca'    { $checksum = '1920893b91aa8f0ee709b77d5c8bd8234250bd854d7b1df1d82674ef0f3ee4cf' }
  'win32/cak'   { $checksum = '8dadd9d2a202466e455faf207ff7697c590b6c53b92c99c9064768d35b9624ef' }
  'win32/cs'    { $checksum = '94f96ea3f782ad6edd41857b14f954c430963c3109c9807b8c891925e01d8ea5' }
  'win32/cy'    { $checksum = '448be084058a8a5498e8cb2a12c155a566791567f91710a0a6efe9d6e88232c9' }
  'win32/da'    { $checksum = '9964e2d21d351c1baa3e1cb3209872c1bd781fbe8f744e3159a9a04b371e5ce0' }
  'win32/de'    { $checksum = '551a3f074d75d77ae587dbd1d9ba34a9682a8a3630e1be98f1b5be0cd44b643e' }
  'win32/dsb'   { $checksum = 'e77690e5cb3c191cf11e133e3e152a7fd40bb6e9d9706f57fe25622bfd5f14f6' }
  'win32/el'    { $checksum = 'dafd942ed175c4b4257e630dbfb18e4489d80d8493e40098ab5c7ece99309f76' }
  'win32/en-CA' { $checksum = 'b0fe9188757b0fc191e7ed390ea62439826a8066f97a70afbb8085a84d74cdfc' }
  'win32/en-GB' { $checksum = '557fca3f86c4837435a3babb7a9068ef280ebbf7990141586684127e28020c46' }
  'win32/en-US' { $checksum = '5aac5c93efc604f62db7e4a53e00d778c36ea97ca26d9308bb75279885d87811' }
  'win32/es-AR' { $checksum = 'f3224a3e8cc2a98537a96625c2349ade49d27e3a217f58f5c33d4208fad49fa0' }
  'win32/es-ES' { $checksum = '9eea5bbbf714413e2416fb6eadb21ae902cbb0ec8cdd5537dc6e400c23dff1c2' }
  'win32/es-MX' { $checksum = '5f3b4d51c49b083ee8fb06a7abd2e4c933a518ca05a8d85621eff2f9a357cd60' }
  'win32/et'    { $checksum = '737ec5e2f849eb8a6a79cf49c38bf4f9930723aac93a58567eb74864ed172585' }
  'win32/eu'    { $checksum = '2c76ae4588c9e6c884cf3c61cc049c721a6c27b358b5886f9baf3d21384db0ca' }
  'win32/fi'    { $checksum = 'b94c7d2dab52c76b2ad22b9db9cf615f5f8145fc7dec76e39467814fc7254117' }
  'win32/fr'    { $checksum = 'd1ccc9582dd31d71337dcf5492696cd129f762d3d162debf8c9f7a9af7ee7e56' }
  'win32/fy-NL' { $checksum = '4cebbc18700c0f80299599b6c5c25e1a729571e04e52dbdf66afc7f76d9c08df' }
  'win32/ga-IE' { $checksum = 'fc94cc4762cc70d35a5ce7c4dc9a0a8c269559a21882e205c4d24b1a1abf27ca' }
  'win32/gd'    { $checksum = '0fbd9940e017cd136fbf0e5edb47e9ec761e21e6f260e670a7fbfe0009ed2162' }
  'win32/gl'    { $checksum = '830ad522c813425878749ebeb745ce0ef285197e80d7e31efd203c80883cd3c5' }
  'win32/he'    { $checksum = '52ec9e97bd521d85f892dd56cb2de6f1882635c44bd5b78300c4c44c77ad8497' }
  'win32/hr'    { $checksum = '35bdea375185566b0fe93b03250a08ba7808c0658db5989b09edbf63700ba874' }
  'win32/hsb'   { $checksum = 'f3e39aa6e0dae6329f62bd8683d18c897562bd24705df5001370f60f94dac506' }
  'win32/hu'    { $checksum = '4727d47247d39a3b2b7afd86a91227345c3e81ebe46bf6c9516562298b8c3a44' }
  'win32/hy-AM' { $checksum = '60264e7f8360e992c562dfa068eeeb09f745fb9e0e1b9093d5e437c884d0dbe5' }
  'win32/id'    { $checksum = '8777b9ede525bea81529e13ae7269a0de13b98294d76d1e10604d1beba5eb21e' }
  'win32/is'    { $checksum = 'b7f838e7fd75fa3bc08a6e639be80ade3b8bd05acf9a8416cea143e917e84722' }
  'win32/it'    { $checksum = '5f4731fe5a09aeb020cb33a07566fb0507339fce40f569a1f576655b80d89c3a' }
  'win32/ja'    { $checksum = '25765cff66b7d2418c833b816169f2f5d876a1e5de9b5ba5aae77800d3393874' }
  'win32/ka'    { $checksum = '57fd4e5b25a06ca8bd0d25ccd375f08e61175d24cf0a4de1707f3ac562e1f9cd' }
  'win32/kab'   { $checksum = 'f459258f1e2ca6e6b8a6646ac6ac9059a1705ce9223c11dc031f703bc1139dc2' }
  'win32/kk'    { $checksum = 'ad03a143a95bbb50f73db656706f5393142535f411e70967f56cdc57b291da7c' }
  'win32/ko'    { $checksum = 'f3f3efaeb27540b0ea2284df2aabbfeea94ed83503cec5ea310226dbc76592a9' }
  'win32/lt'    { $checksum = 'b3cafd77ae0bb10e3a5ba52c410035122f6c570f74c50e327ba78bb2a43cc6c1' }
  'win32/lv'    { $checksum = '370ae0ddda1fdaeed788f4312e27e5f71412748c70d20a005a834f44719e5335' }
  'win32/ms'    { $checksum = '44b37823b520e1cbb4644b1b27d5465aaf54e552817350df22e55cee38458701' }
  'win32/nb-NO' { $checksum = '5d1b549fa96b8180b9fd4df2bbee924801cf7c754964a3ad58b5c31468561f5d' }
  'win32/nl'    { $checksum = '701efbcfef4978d7f2d36237c7053428e9458601aef26c822a96d847d78752fb' }
  'win32/nn-NO' { $checksum = 'e75c4772e37058740cda9cf427033ea93fd30d829873bb322187341dd256e851' }
  'win32/pa-IN' { $checksum = '75d6a6712dab7a5d014524e7322fd14409648faff9224ed9ce609da26b9e6f52' }
  'win32/pl'    { $checksum = '3c8aa45cdfc083adb2a0817bb0507f97fcb6cf3d95ebbecb9446c5670e938c6a' }
  'win32/pt-BR' { $checksum = '708c8998ecc194f5651bc9c788befb34d359a6de9f7f307516d9650c46a66f4a' }
  'win32/pt-PT' { $checksum = 'a8ad33b9da45597cef9569641ef64411406f4223ac6e9d16035928633a8675e9' }
  'win32/rm'    { $checksum = '419fb6d332d938801723d1dca43213f10396c04526016f6889d24bfde5e43fd8' }
  'win32/ro'    { $checksum = 'f14038b57f74c86bcb04691fa6fe4476c1d6224ecba168171bc3b261439b4dd6' }
  'win32/ru'    { $checksum = '3eeccd2dc5dc656d52f9567f2e82525c5e29c8b513fc21952ca540733669f322' }
  'win32/sk'    { $checksum = 'b8d1d60327ba9b03bb3d30650735557323c399bc836b503a0f8649ee4260daa6' }
  'win32/sl'    { $checksum = 'c62699738a9ef9549330d8c353ba9cd00c30c1c014d6e909d5a7c8d64c2a2058' }
  'win32/sq'    { $checksum = '97778ee3f616a6f2524346f9555a9f4f01858ce24fed03c5fb86a73bf3f85a94' }
  'win32/sr'    { $checksum = '2a9a1057e817dc8f277cb98e36dbd869f70cb4a68876e3845f2fc20fada66819' }
  'win32/sv-SE' { $checksum = '112cdd6afeb850d5236fae8737acf64e77e7031538ad47a1b653ecb6c2de3d21' }
  'win32/th'    { $checksum = '5164000be8b638b31b7df53540ffd668d7e94a73a2d829fdf386e76be8801903' }
  'win32/tr'    { $checksum = '423f1d28610f8f8a5fd26147b4ab1c044adebd217d4a6ce8ea7775c6dde4419d' }
  'win32/uk'    { $checksum = 'fcd91ff2fddfa055a43c07032afb445ddf28521d508739007c4a0fb3e601281e' }
  'win32/uz'    { $checksum = 'c261d9d69b9c8a6a7487bb8e277ccdc2983649fe0c42c89f7eaecd773d8306fe' }
  'win32/vi'    { $checksum = '857c0f32c4facf07dc951e7cb4255c4ee6fee88138fbb42f3927152a9b9dc37a' }
  'win32/zh-CN' { $checksum = '0e563e3d8304976c47d5837a74574fcacc2611d4eec6b16a82d67aa8bd93b8ef' }
  'win32/zh-TW' { $checksum = '7c47b25b9a66abc088e0ba8b933cb6b322f740640174897ad174699853c7e5f5' }
  'win64/af'    { $checksum = '4e0de12c513651d8f52ee741e27dcbd5e86b67beee4ca7a52f9fd457b5a7f3b6' }
  'win64/ar'    { $checksum = '232ac21f6c8338d549e5669b43094a2a8541cd103a12b152b99ff889572549b0' }
  'win64/ast'   { $checksum = '8fe3b1f80fd70772d8d1806efab5d459291c96ce036750be30ad8dac94cbe344' }
  'win64/be'    { $checksum = '3eeb73cefa0f206b555ca9ff8eb6a164a4b50d1a1f191d9231884e8ba7d0dd0d' }
  'win64/bg'    { $checksum = 'bda8688ab3ca68b483e51469fff5b89d65ee905f463e3656c7cc46f3080a4a84' }
  'win64/br'    { $checksum = '7caad11887898ecc5e22f88e0675eefa80603ea33b0bfc7d4c280983cf5fd26f' }
  'win64/ca'    { $checksum = '8b6a4bbae0a5831eb2f4a46d568fb518f9f2ac2d889ecd4c062819ea73a9a0fc' }
  'win64/cak'   { $checksum = '7b8e383479e37793bd591b74641d6f37b8c51e4fcf122f5b500e1223882f76d0' }
  'win64/cs'    { $checksum = '9e002e388129e03e710e928adbbcbc3ae4fc8be5eb8becf401e262dca6d0cfc4' }
  'win64/cy'    { $checksum = '2ef6ffb779d15fd97f84cb0b88a9e09ad7374c04142ff569ce029ebf34c55fe0' }
  'win64/da'    { $checksum = '7f9470be5bf98ca294f5ad856d5e5663fe02f1243c5de70adc76c3670cbc55e4' }
  'win64/de'    { $checksum = '174052325ad7f14a7b686efe09076f427ea75f8c1298983cc934b1d0b5b11941' }
  'win64/dsb'   { $checksum = '363d189496a1ffefbe821ba1adf6946e2873141cf6078e73708df5731943b31c' }
  'win64/el'    { $checksum = 'ccf9eb37afedc90de36f1f25f23c9a8082a3cc1cc7dd679da812a1a6be40f0ae' }
  'win64/en-CA' { $checksum = '0382994a3abce9e275f46e732b6ad27df00c8a716c075137c25ee985b366527a' }
  'win64/en-GB' { $checksum = 'b49b6cf0e388bdf12f819a1a1c3996df721cce367856743949af5ef2b3dd70b1' }
  'win64/en-US' { $checksum = '3cd1d51b944efd7a6a920a11d9b5854617f6e01f809aaa3bac137e90cac84671' }
  'win64/es-AR' { $checksum = '5aab70bc0a1ca698d7bbc2600290dc344dcf39463bfa46e014af40f855874555' }
  'win64/es-ES' { $checksum = 'bca63b6cdb486ef1aa6f29975c45d5d8c85d272cf0e1caca4716401b7060da19' }
  'win64/es-MX' { $checksum = '9c7ea333007b4f20c7bd193bd8478087deb159bfc0309337960e9f003069ae5c' }
  'win64/et'    { $checksum = '796094941fad5b2aad948d460f17428056899527ac6c7d43fbba21c59cdf23f0' }
  'win64/eu'    { $checksum = '2dad192074ef88fc68c3efa465a7fcbe62a2298d50a9ed4239dcbcebf6dc2e32' }
  'win64/fi'    { $checksum = 'd918a1027504888369dff35958d52936ea33c7483556956787fa886c44bf8d6f' }
  'win64/fr'    { $checksum = '2a83783a3c1702ea9f51bde7676d295d7eced7c55b3c77daec801090ed0c610e' }
  'win64/fy-NL' { $checksum = 'f63560de035696efc942a964ffed708fb6efb048c380e32fd8681ed9dda4536b' }
  'win64/ga-IE' { $checksum = 'd52c8ce3177a1459294542c34a35f5950b95d98c680b104360f09f013fb6a69f' }
  'win64/gd'    { $checksum = '4a700fde12e54c7536858f5fb52ba74e27080508f8e1e986c88e870a6b5e50de' }
  'win64/gl'    { $checksum = 'd401b7af190291eae4bd195dcac98692508fbbf7a67b128e9fc8c2dfdbf2d7c7' }
  'win64/he'    { $checksum = '6be2df4fae541e0d1d21fb3284b64153972d2d442c4a2c1b12ad11b281528e61' }
  'win64/hr'    { $checksum = '0b2de056fb889b1201b1f0effe5350228081ea796a02bac0a5900d60d7304e1f' }
  'win64/hsb'   { $checksum = '0f7c82087a0adc0951a2077437fec17f1221bd7fde2ba3456eda0f2e4ed0bc73' }
  'win64/hu'    { $checksum = '7b8885c2336a26d897a14d82fca56a9e6942c239cfc69abbaf309b798d4ad6b0' }
  'win64/hy-AM' { $checksum = '5fb4ce4619ecd8d89dbb3df2f037d0d8384ba5884681aca25a6951e96815c190' }
  'win64/id'    { $checksum = '2922763d5797098e963ba117d35e17e35f47e886157a9b01305b77c7991ae6b3' }
  'win64/is'    { $checksum = 'cba0cbc5a0a89c876099c41532ba814f9827dd6eeee394a323469f7ff0f7791e' }
  'win64/it'    { $checksum = '14fc4aec4e5a9df481d70b79bcee1cff0ad19fe84373998f4b6d642964dbf614' }
  'win64/ja'    { $checksum = '797e8e2b1420d73bfbc0f449d57251c308b42982825c4d5bdeccd2e67f4300f3' }
  'win64/ka'    { $checksum = 'dafcace9decb831aa24bb1007bd8d14d17e0e3c0f945bf97379c7df8743b93ac' }
  'win64/kab'   { $checksum = 'fe06f7fda6130ae1907557dc8625a920db8999596bab8db6611ce20a601d9b46' }
  'win64/kk'    { $checksum = '336640353840b1abb751509ecdaaa00771dd64f05106850abe5dd9ef45b43ce5' }
  'win64/ko'    { $checksum = '481f333d136695b3c6164e002d17e3b8e7801241d8221a77b8547b4dfe312840' }
  'win64/lt'    { $checksum = '140681edb253a174d7eac68f29c925c401937f7d81ed8cf5d21c30d9a5a32ee1' }
  'win64/lv'    { $checksum = '9f43a76705677ff5852722f1cc6bedda25b3c817d5d997e864797b0d2c2524c4' }
  'win64/ms'    { $checksum = 'c33e386addd0e45a8e51823ff8e656fa63556703811a9585279b5d33cb5ce1fc' }
  'win64/nb-NO' { $checksum = '72f8d2fdedf98147d08f369b32c524599d59f2e05d02137f19221a5949f1886e' }
  'win64/nl'    { $checksum = 'e3db71b93bbf3b8ec89502efe1ca3e1fbadbbdb49876a4ab6f02c2d9836bc94d' }
  'win64/nn-NO' { $checksum = 'c8d7e6d0bc3dba8c23b23a5c7269a25e27401e5ed3ca494e420eaeb464d21e63' }
  'win64/pa-IN' { $checksum = '2f4fe5bcab8899780881e38fa104ce3bca22d907297476810372a40f13f54d36' }
  'win64/pl'    { $checksum = '02f842b63df049a6d296c433b6c4d3e49fad228c8f048f8e172755dfe3de25ec' }
  'win64/pt-BR' { $checksum = 'cd5457e9021a78f632d13719215846324e83f51a66db5909c4ccc48eb27c2897' }
  'win64/pt-PT' { $checksum = 'a2a420e1c80512214894fab31c29dd698945ad9dd69ba0ebcefd6c15cabe10dc' }
  'win64/rm'    { $checksum = '9046f54d9dfcd9df7f967d28cb425af6d045c76034a187685dd08a817bd0af27' }
  'win64/ro'    { $checksum = 'e0bac0a74fec1c8b09be346af22dfbb5868ab7e179c548763b51e1557ab725be' }
  'win64/ru'    { $checksum = '7b19d40c6c5e91ac270b8be75f9a2cdb510b5ba0a5cd824e5721ef957f06954f' }
  'win64/sk'    { $checksum = 'ab0ca5b27af4bd26d3d270803b57e85266d2e8e89f676c0bc9fcdcae9b543a40' }
  'win64/sl'    { $checksum = 'fc088ae0c7a0a819b8ae619246a48d203d65fd9d4636485029e220f3f7086568' }
  'win64/sq'    { $checksum = 'dc95f56322b0e3358395e4239631c3bb4d79ffb13e8c0289dce0c42596698b31' }
  'win64/sr'    { $checksum = '4948f2c32458ce4072e55e0eedb329f78f92f9c52934e3ab481aa438486ac73c' }
  'win64/sv-SE' { $checksum = 'e81bc58314e2cae5697dc74c84ecad2c72a3fb246f09fab7ea7312d7fe84f35a' }
  'win64/th'    { $checksum = 'c81607aaf95d6795f47eb91977203f7f939154e064d0dcc89a3505440bf73c48' }
  'win64/tr'    { $checksum = '00309188cee3b6e33002eeea4af98d4f908927109db4ee63ce1c89f7ff749b21' }
  'win64/uk'    { $checksum = '3d581e4f72122ee6a2864f37f5502d3cebd648801c2526d5fe11a4fcfddbe1bd' }
  'win64/uz'    { $checksum = '26b7ffc91b79109e80488888d90cefec263b22fca56c62dcdb45035b95ad7479' }
  'win64/vi'    { $checksum = '60035902400becd28b3be722feb3443a256d6507101a666d27b8fe3a7af13495' }
  'win64/zh-CN' { $checksum = '52ff0d424b8812c329e56ac931ca7343ca0d6a6cf30d822b90ebbcc0d1784cd2' }
  'win64/zh-TW' { $checksum = 'e8d86004cc9661551818a52c38faa009f963152c349d9e7ef6d8188799933a87' }
  default       { throw "No Thunderbird $version installer found for '$arch/$language'." }
}
# </checksums>

$url = "$baseUrl/$arch/$language/Thunderbird%20Setup%20$version.exe"

Install-ChocolateyPackage -PackageName $env:ChocolateyPackageName -FileType 'exe' -Url $url `
                          -Checksum $checksum -ChecksumType 'sha256' -SilentArgs '-ms' -ValidExitCodes @(0)
