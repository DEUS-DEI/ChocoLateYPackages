$ErrorActionPreference = 'Stop'

# Fail instead of reporting a successful install that did nothing
if ([System.Environment]::OSVersion.Version -lt [version]'10.0') {
  throw 'Thunderbird requires Windows 10 or newer.'
}

$version = '163.0b1'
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
  'win32/af'    { $checksum = '5e4140be93ebe3aece47d5e3347fb2eba972936a84cf312f0d24a64ed63842ec' }
  'win32/ar'    { $checksum = 'bf1a17c04b42fb5c137cb544a8ba83f2375a8e647ce1ba5f286bbfcb18aa4c95' }
  'win32/ast'   { $checksum = 'd70d6ba9e7fc1d2e6e2d990cad916fd81c7b86aaa58969fb77f24b442e9c0e3b' }
  'win32/be'    { $checksum = '06d650922c0c7c761156576258fc3ec905f6a3a3ef90a505b014a75ed1b5b226' }
  'win32/bg'    { $checksum = '28a73008961849b6c90dc2e890196780aefc6eb2d484af8640732f4a6311aa8b' }
  'win32/br'    { $checksum = '7c1a09cddb860ec3d830c105e1d1c1e0f92a05026137b0bf5e33b41c2d704e0a' }
  'win32/ca'    { $checksum = '7199a65bfff1722002a9260e8ebbad007055895f7db57aef4b3ca963c297b0b6' }
  'win32/cak'   { $checksum = '4f9b2fba714f3e91380eda888dc68c90099b327e510df32074b5c4c39a5fabbe' }
  'win32/cs'    { $checksum = 'f933d125369945d7e6d8e23ba118e507e6e5befefe463418c0b8a82c66220c80' }
  'win32/cy'    { $checksum = '59184113eae414d360c23614f7b31c12bc08afaa6f053382731d6ededbbdb867' }
  'win32/da'    { $checksum = 'd8da98eb800f69c1b0216c320bbb4b8d1b62a4aaba6e4ded06dcf745c6c425b8' }
  'win32/de'    { $checksum = '4e19489565ac71493ca771518303340ce2c1e38b0b1e1d99224e4ea52c4f7e58' }
  'win32/dsb'   { $checksum = 'ef14f7d1d8ca141494dda680ec94af83d17199f797c7592bb6d10f64ffff255c' }
  'win32/el'    { $checksum = '487ed45a80ed6f232f2f1330b9dec9679535082bed2d53f80e806c8e20a6f384' }
  'win32/en-CA' { $checksum = '5e7cee8a8b22611046ba4b266313faa4852d1254ea38e280002783ddeda589b2' }
  'win32/en-GB' { $checksum = 'aff227ae7b61788805285d8aab0629ccc9dc12ff5da3d5dc3a2fafce0a1203fd' }
  'win32/en-US' { $checksum = '3393a81f1785b7747d22cd96eacf8044694b111140095226236ecdf2fb016bdf' }
  'win32/es-AR' { $checksum = '7fd0d60639d660f8e2c93265397bafcbd8f080a65bace3a47da53a96436d8c72' }
  'win32/es-ES' { $checksum = 'd46aa18835b86dbb7340ebc6d14461bace876e0faf5d07668670df47a85b6948' }
  'win32/es-MX' { $checksum = 'd696377c9df5b0bccbd3f4c19c4564543b1a7e47833b82eb4be136a9adbdbf01' }
  'win32/et'    { $checksum = 'c0fae47f8db230db75eb95dbc971f836a13a0703e8611083fa80244945c0b88d' }
  'win32/eu'    { $checksum = '62f494deb162091c5bae4a9095b49c9697b5a0335e99b23d4850490290b1ca99' }
  'win32/fi'    { $checksum = '3947cdae63808c1b0d8a15f5b5b53e70a8b9a9ed0f63bd1413bfc6ca73838ded' }
  'win32/fr'    { $checksum = 'fa32b4490529be5190cc18942c003330f99c83dd8a45d62c2bf11e41195155a6' }
  'win32/fy-NL' { $checksum = 'd252b0e5d1fbf0067629c988aa8d475b4a5ee23ebeefa5106ca5dbc892ffc341' }
  'win32/ga-IE' { $checksum = 'f52e2be3a682a44c99145b12b797c0dd0ac04e472841012c91d28781084fd70d' }
  'win32/gd'    { $checksum = 'cdd97bb88e3d5fc6c3d0d979ac2937cc5c32e15ea10712c4e9d1ac8499e9c2c7' }
  'win32/gl'    { $checksum = '6478e7862ffbe1b6bf29bed988f53b03b5aa3fcce64c7585db0c73e85b455e15' }
  'win32/he'    { $checksum = '579c0c3b33035a20568054a5e9d0ec525ac7159020707963c963004ef693ec58' }
  'win32/hr'    { $checksum = '0a5763f082d566bae1664322b7089f0d235d666c3b3a13fbbe830c6a80b7bf81' }
  'win32/hsb'   { $checksum = '490e20f1bca260d62df42f337e42d93ffa97a4fc8f18e3380cddb654e81fe32a' }
  'win32/hu'    { $checksum = '0046646343c28dc5c47c0164d135624a652d2cc4571debfefac2583665674678' }
  'win32/hy-AM' { $checksum = '6f98f05d24050c298327a88eecb6c0bad73e76b27c624a40dff369b46bddf4b7' }
  'win32/id'    { $checksum = 'd35fe646beb777ecf5b0d71979e36e7369b211d58e212f9275c5f507a5863a3e' }
  'win32/is'    { $checksum = 'de110dad217a16c9d25bb1d7bd9a9f427aab9c8909c646532ca59f2e308df436' }
  'win32/it'    { $checksum = '7335de1775534950e43e6134483e92a98f17cc0c1547f55399f76d3d838d8882' }
  'win32/ja'    { $checksum = 'ed81bccb574f237575904d9f734b3dc215edeef7103d014928710804fe487182' }
  'win32/ka'    { $checksum = '7076b616caa7630dd8d9b33b2c760fb4b767112af4a0f6399cc8a2aa13ce22e7' }
  'win32/kab'   { $checksum = 'c4293320462e3a6d50e96f6e969f75189b4963ed11218bbcefc62811e41ce95e' }
  'win32/kk'    { $checksum = '277c556692610288761e18e36a4a329d6f9840127478e33df5db7c11155a5270' }
  'win32/ko'    { $checksum = '4d7b0108aa7017555d921152a74050befe86f0a809b495d421bc9d7bfb7587ab' }
  'win32/lt'    { $checksum = 'baaa2b53a6e39850dd017af369f429e63c586927773ea375738b3fc46b2d79f5' }
  'win32/lv'    { $checksum = '8232f7799fd397c16cc7fa13e24165e0cd66d5387e463d5ec76e9e4847d6a5fa' }
  'win32/ms'    { $checksum = 'a510c1cf0f161469df8e0857fbdcd65058d9e2af7fae0b45b88d6fa6c53a3a20' }
  'win32/nb-NO' { $checksum = '0d1e0e7db5046fe6c981e981e1b1fe4e33c0f9d2c76171be7829b8fe8838754d' }
  'win32/nl'    { $checksum = 'fbbad1ef9d57c824d6fdfdb96c77bba35090db65689056739ed30e0a5e775dde' }
  'win32/nn-NO' { $checksum = 'b7f8d2697b181817eeb41c8cf833581885828942aa789bafc8ff858daa844a8d' }
  'win32/pa-IN' { $checksum = 'cb62f8fe3f722eea977c85ab5dd5c60934a536837cda08629d0a2a450f8db3c3' }
  'win32/pl'    { $checksum = 'eee45b329c135cbce8f8a2f7754fd1446433a21bf06d982514423934cbaec844' }
  'win32/pt-BR' { $checksum = '446a0c7737683fdcb1889073ac3006487b6d8e6f76087ccef285a9dab9cbd31d' }
  'win32/pt-PT' { $checksum = 'ed5d988c124557368efb815ecb0f359896bd5ecdd9d01e67fe196cb157da068b' }
  'win32/rm'    { $checksum = 'd86d8f68bb7acf34528f53a824d06b0489b156d4e1d37cd8d35f5da3d7ca6004' }
  'win32/ro'    { $checksum = '0072ca19d37f68cbf85bf630a2746480787eb658789ddf014bcfead61979ac5a' }
  'win32/ru'    { $checksum = '1b1282317dc2a786125a576a93a9152271d8c49a1e6ff262dd70b5b6fed7fb56' }
  'win32/sk'    { $checksum = 'a79eaaa7feadcdbd255acce50fe96d26e488b3ee22b17358a4dd31cf6ec03f01' }
  'win32/sl'    { $checksum = 'dc104d7bcd227bb61cbef8be2ceb90f5b7d506a72ee6da3539f224c05f2e108b' }
  'win32/sq'    { $checksum = '637ee390512911d2aae47955d7719ea579f974abcb7407bf7a3abfafc31b1fe1' }
  'win32/sr'    { $checksum = 'c6e6103b8180e844ece61ec0bf54aa8d4abfed554346207d3b59b575bc1b2bf5' }
  'win32/sv-SE' { $checksum = '88dccaeb0399abcb1d36669e7b2435f060abe10a033e65e82d1f5b56acbdf7ae' }
  'win32/th'    { $checksum = '2083551e015d6534074a22b7678ce8cd6feef49a116f3c2d44646b516f03e31c' }
  'win32/tr'    { $checksum = 'b3dc633469a9ac9f225367e036d5dbe4c77b1903dc6cf87a42d8ff4d4a7b722f' }
  'win32/uk'    { $checksum = '416649aeedee8a016d9491422a1799f1128073823a38d9d3d96045528d6cd762' }
  'win32/uz'    { $checksum = '9717a850ed5277af18364e3bae6a19c1b1276a5cd9bc93183109bf7dbbb0e9e3' }
  'win32/vi'    { $checksum = '770e4894e2fa818177a3c94fa4576d7b1458aa553bb0a3837660d41468c7fe59' }
  'win32/zh-CN' { $checksum = '43e13ad1ff3022c3ff3cf76d33c52a8ae2892eadab799b3385c361815fe59ca5' }
  'win32/zh-TW' { $checksum = '53b3e1aef1a8d52f033837596e758df896ffd0a386908e5ffab4714e71bd1725' }
  'win64/af'    { $checksum = '3d8f9b7bb08d11849598f13d23c80050503f014e6df04154ad5b0659141b00bc' }
  'win64/ar'    { $checksum = 'bcf006f222e0c2111368fdfb8a739827b29a7b266b6648b2b1dac5c8b8a6dcd9' }
  'win64/ast'   { $checksum = '28d08b9d6585858e1823f16f063de73a80c8474756f0a5523e2d2ff510d59dc8' }
  'win64/be'    { $checksum = 'c8d6723f80b0e9d441ff5372c16aa20e0fe188931e9f3e97f003f212ea4dfc16' }
  'win64/bg'    { $checksum = 'adc0ed958a5a94fb1edc9665e13137c10e29d5253e3a4cb726072fd770984cc0' }
  'win64/br'    { $checksum = '689a7a7a78f54ed209c1eaf36512634fbbc5b0aba1f5c6a3727abe1c7c93a223' }
  'win64/ca'    { $checksum = '515d1848cf7395e08733bfd62a65751d370184abddf3c669d1e1852079d6296f' }
  'win64/cak'   { $checksum = '5c920e66a684fa44aa8d84c6f803dff55ff903805043443c7d3edfdf2fcf14d9' }
  'win64/cs'    { $checksum = 'e33a11ac67a96baa3743fcce5c9f0cf4906e0ac809fd84fef666447e1c5098de' }
  'win64/cy'    { $checksum = 'fc5838250f2375650d6d1c9e87935c7c6e27aafd5f4ed047dcd2a676967eda22' }
  'win64/da'    { $checksum = 'dee0b02f9c3be1dd198b0c79b897105a76d3e85f90a5013f41e16cf3c6e3492b' }
  'win64/de'    { $checksum = '30d73d07d3c41ed600a44513f41c87e3d13bd2b444139144d27cca162a188f94' }
  'win64/dsb'   { $checksum = '1c97431a99c84c2f4853835e893a6bcd326cd183e66a785feb4ae781ee3ed3dd' }
  'win64/el'    { $checksum = '4fcbaabff2ca3460e45756719c9aa9bc81788024ddd0c7fdf62798cf9c6159d7' }
  'win64/en-CA' { $checksum = '79508fabf580fb903f31e6d61ac2af2b52781e81a382c011831aefd7389bdeb5' }
  'win64/en-GB' { $checksum = 'd5cb5b03cde964f8d7e435dfc2d15172aa3a4d0af2516769f28b11554b3e6874' }
  'win64/en-US' { $checksum = '4869d33abed4268fe534331ee071309fa90bdf6c21ce2de626d84605f7311679' }
  'win64/es-AR' { $checksum = '753060688932632b8cf795601a814149b28d665f294ede1e69e3b0490a3fd8a0' }
  'win64/es-ES' { $checksum = '4a04d63472ad3ff48b0a0ab3d516581b5caf0a23ffdc6ddccdcbe06721728793' }
  'win64/es-MX' { $checksum = 'd207a0ad61555d76befe1937af8aa4442fad54f2430035fc89b5a6cb26c6fe18' }
  'win64/et'    { $checksum = '5715de251a065ea5a8dd886aa2b2670397ba8355f7a8dd8d8aaa1f8d9bff0f5b' }
  'win64/eu'    { $checksum = '6b6f2e2b6959ba04f4278bcf13a49a89403fe2373d0cdaebdfac30646a454c5f' }
  'win64/fi'    { $checksum = 'c0ad71cb7801fd4cfebc6a66ed54c9650989095e5181f989982055be48d08361' }
  'win64/fr'    { $checksum = 'af10a24944b924cb8be7f60b4f9c7355657dfc01bba9d3bfbbe276a6159f3931' }
  'win64/fy-NL' { $checksum = '448d8d6598df25f745d8fd573e6a08e70d2c8b01391358534170b9565d5bb41f' }
  'win64/ga-IE' { $checksum = '8000829facd03b59fe3fb0c39e1c73d016d20c8671bd3ac86395f0403f647e8c' }
  'win64/gd'    { $checksum = '1948af82478d558862ab0ec2f557de2e63eb99d198801c5d9463c3822a142f2c' }
  'win64/gl'    { $checksum = '2a39fdd76185944936de84e08c3940a5793d875d7e38e5163c5499a6c9ca0f1a' }
  'win64/he'    { $checksum = '7d80a478d853145ef81d0c1f0ed0ddc1346da588e5de181a9eac33df3f2bcc21' }
  'win64/hr'    { $checksum = '40f8550bede1ed46716d3ad7e97d7ed0789e9b08b2b600ae39b0d1e7ec1376f3' }
  'win64/hsb'   { $checksum = 'b5ff2c2ada44ef2da4fcc9672130fe6f942a0cd13d0c334222daff90bcc836af' }
  'win64/hu'    { $checksum = 'eed910cfdd91d73ee148ebec4dc0895d4a405c8309f2d6e88b52f5872234a66b' }
  'win64/hy-AM' { $checksum = '8e4f7f151c981b1b261c01be9d1a103e2c9bb1ca1296ec3f01a384f4c7dbdb08' }
  'win64/id'    { $checksum = 'dc91f9cd551211de4929816852702302b44088dad0ed69cc06beaad9ae76550d' }
  'win64/is'    { $checksum = '56e4bc007cf8d1bae97f6b013c69c8bfa58f8a120991e7dffcca582015a92adf' }
  'win64/it'    { $checksum = '0ce56e7cdfe98999d9456c5e75179bfd8a7cdaea5c90f268441254ab9a8f8653' }
  'win64/ja'    { $checksum = '904a93eef0acb58da0962b51fcf8ccdab7cce595b3d503ec2eff8ffcaa69e998' }
  'win64/ka'    { $checksum = '6002087c62c3afc6d2861a3df72c55fdaa5089285e087aa2dbba1c8d18efb5f1' }
  'win64/kab'   { $checksum = 'c26cc75719de84a6b6f2561e27c119d83dae5384f96b5e556b87752ccedadbe2' }
  'win64/kk'    { $checksum = 'aeee3c8b93727e268d1b796ad4b3f019d21dd07ed889ed89795eaa19b9fa902b' }
  'win64/ko'    { $checksum = '433710a573384ccb0c77a4c384440f7496a84b53830f5422a5875bd6ded8e0af' }
  'win64/lt'    { $checksum = 'e495084faef21c310d86bf9e3b66fd95cc3c5edefde6765e1e8356813138be31' }
  'win64/lv'    { $checksum = '81acc6e5e74078cb97546b03fc2b171f20658929d04bafe546c3c8970cfbda16' }
  'win64/ms'    { $checksum = '3e8854bdd2ecef3521d2a0b5061c30eaef19a2dc34c2721dd72cdcda67accca7' }
  'win64/nb-NO' { $checksum = 'bc96e1b94d205ee141f4d5146827927150ac3038297e63e2d174d3add1a68d71' }
  'win64/nl'    { $checksum = 'c7d95801a1a3e6c8782b6c71624891a9ecb42db9e741ea6b088bd42953cd7336' }
  'win64/nn-NO' { $checksum = 'd5e4b703eed79bfa8b7404903b57cbb7b7c6ed0c7092eba1ff86f5326651c7be' }
  'win64/pa-IN' { $checksum = 'f9ef9159f87a78ffebb5c2725308d9f8fe4f82ee819aad41438417a29226cf16' }
  'win64/pl'    { $checksum = '3081c23ffa1cb3d9d0a2af352ad757336d0b2d4c7428ac4ad87cb1684fc52791' }
  'win64/pt-BR' { $checksum = '8ef722b4bc075c9e0f665ebeb3375eeb7bd6f8494875d8fb5ee8f047ea9ed5dc' }
  'win64/pt-PT' { $checksum = '701b8528ab1c3a7cd76ed229fb0a8bf09730d3a2dbed51366e3a7b1777f2016b' }
  'win64/rm'    { $checksum = '895b4d6e5a1b04bd402fa9f1f1eab764ffe9863dbabd50ca600ac0220d2533a5' }
  'win64/ro'    { $checksum = 'c45175c5ce2812e5de7cd0b3851e3742856894f4b9bd022c75caf4f4f38e52cc' }
  'win64/ru'    { $checksum = 'a1b3d9ae5a6f69bd7f415931fa8cfe802952c745ce6ef2cef76cb3228c5ce8ee' }
  'win64/sk'    { $checksum = 'b63732cf8577ae08dc201f3ce330d958cc64f89e773e06513a07356fd5af69fb' }
  'win64/sl'    { $checksum = '8278a032e11e3c32e7b23fba654539794a903634f077f6069c719eff2c795935' }
  'win64/sq'    { $checksum = '686957965d8d5f27bd572e4781e42814a6a52f3c1ec16e2e02bdaeca7a17a91c' }
  'win64/sr'    { $checksum = 'b6795c52fc68be9c15dff2c1f6afab7ab06eeecb2192c8798a60b5ec63afb020' }
  'win64/sv-SE' { $checksum = '50e0112463ac6b4a2799e361fb8bf6a2bab7ac11691b04a7e6658aac74b1814a' }
  'win64/th'    { $checksum = 'dbb36598eaab9c7affbde80073aa67b4b4466b658716789af8e1f6745edd43e9' }
  'win64/tr'    { $checksum = '68aacf9db773cb0879057f861ea073f13122a13de39999089af278065d6ff194' }
  'win64/uk'    { $checksum = 'c5a554b8f05d9f2344b130e8def39a4d0a4993de61fa71825f7ab4df569560f7' }
  'win64/uz'    { $checksum = 'f8f968896e0141e0e6bad197acc5d5a5d69bd3e86cab896c6307fad463370034' }
  'win64/vi'    { $checksum = 'cff210604e48d72011c474fe30d47bf47a9e651fbb6f718f44529f3eeff1b4fa' }
  'win64/zh-CN' { $checksum = '405b9123c18460b803dafebb36536e271c383c028f20b7e543df86c2f4c93b1b' }
  'win64/zh-TW' { $checksum = '19f2be7dafbaccb7b1dc1a916f89656c6a4aaf608682f9504fe28839bd56358c' }
  default       { throw "No Thunderbird $version installer found for '$arch/$language'." }
}
# </checksums>

$url = "$baseUrl/$arch/$language/Thunderbird%20Setup%20$version.exe"

Install-ChocolateyPackage -PackageName $env:ChocolateyPackageName -FileType 'exe' -Url $url `
                          -Checksum $checksum -ChecksumType 'sha256' -SilentArgs '-ms' -ValidExitCodes @(0)
