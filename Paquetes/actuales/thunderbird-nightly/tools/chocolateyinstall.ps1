$ErrorActionPreference = 'Stop'

# Fail instead of reporting a successful install that did nothing
if ([System.Environment]::OSVersion.Version -lt [version]'10.0') {
  throw 'Thunderbird Daily requires Windows 10 or newer.'
}

# One nightly build, in its immutable dated folders ("latest" is overwritten every day)
$version = '164.0a1'
$baseUrl = 'https://ftp.mozilla.org/pub/thunderbird/nightly/2026/12'
$build   = '2026-12-03-18-56-05'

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
  'win32/af'    { $checksum = '266ef1d366b1b6e8db3a139bb9681ec119951bc42c2894faf3900ee2f8537477' }
  'win32/ar'    { $checksum = '0c18f052e22713c412588167b0b8d393719150679b5699d9aadbaa07dba80884' }
  'win32/ast'   { $checksum = 'b19f1324142c050ae79455da8d516fe2479b490d7c4904583c6a122db77721d6' }
  'win32/be'    { $checksum = '83d46bd1835e746055153e7f1a6e3bac1d01ed77e8a05edda26dad805589bd2e' }
  'win32/bg'    { $checksum = 'c3c4bdfdee751b77e19d1ee6a59b7cc12ebdca4084aeaf2cb02350222d9b5da5' }
  'win32/br'    { $checksum = 'f7f3eb6d1d939dac0a7a144775cf37dec3a849624ed10fe927cfca39d5c5d4d8' }
  'win32/ca'    { $checksum = '934d4d9cd2ce12d58c2cebacda76e2f93737bdbd6056a4eea90bcafcee0d9d40' }
  'win32/cak'   { $checksum = 'e864418cabcaeb81b6c011682cb279a1d019d53f4059a9410426b8396cd6ceb2' }
  'win32/cs'    { $checksum = '36609c93ffb6a83f1ba724b52cae3e6e9c07840465f251adb3a731f8d432540e' }
  'win32/cy'    { $checksum = '80c1d66fe5eb0e8df27b041ace2d93c13d734d261ed9f111c803ad668e1b06d5' }
  'win32/da'    { $checksum = '35b51e5086bda30681d18948d477bb8525951067b1de02b725b68f438efabc98' }
  'win32/de'    { $checksum = '8698887f0478afc5be4bdc5bbb1df5208a71ac30fe9bdbd4f00448cd20be3bd8' }
  'win32/dsb'   { $checksum = 'b91ec77b0d1c52573d47aeade2554db16dd8108b885fae1eee2e18ae3713d4b6' }
  'win32/el'    { $checksum = 'cfbe98b0807274e5695a7b0a2e2746e52d1967e4fd6df179e9ecc128ee8f1390' }
  'win32/en-CA' { $checksum = 'ef9cbc62ecdf1f910d17c5ab951fe801ecaebda61352cf8bb07b194c3db098d5' }
  'win32/en-GB' { $checksum = 'e109528cf01b080fc5cb63ef1ac789d56264ee91bac6592e2be3a9eac89f7138' }
  'win32/en-US' { $checksum = '873a120db0a44a72cf9b47b517a71ebfbeecad937dda045a1cccc92934dccdc0' }
  'win32/es-AR' { $checksum = '6f91dd3cd1bc349302b5255ef41711b757c751d406ea8603fe9e1fe5d133f748' }
  'win32/es-ES' { $checksum = '7113f1e7654dd3faeefd2b20b9d76139b15a2a41467c719d500fe3ea761a71bb' }
  'win32/es-MX' { $checksum = '4a8bc3f2b295209948adfcbbc42b7bbabb86765f823766ac05464a0ac711b0b5' }
  'win32/et'    { $checksum = 'd4140a5f8f6fac5a22f2f9702298ac43a9b92512b1613bee6741d072e289d442' }
  'win32/eu'    { $checksum = '597804d96243ecf38749284497b0e1c66430b3ef1f52418d392bd431f756ea2e' }
  'win32/fi'    { $checksum = 'cca68ef4dbcbca7de60f89f6deb4bf962a16fd29a8166561d23999756391375b' }
  'win32/fr'    { $checksum = 'a98d88f44998765d33cd4e7bc06564c63c54edb73ffe90805d437f41c85a4e76' }
  'win32/fy-NL' { $checksum = '664158fbc34e76034ea9169436ce9baeac999f1b269ba936e0b91b7747880cac' }
  'win32/ga-IE' { $checksum = '2cfc8872ee5b27df88fcb55ad2718b92589a91ea94d4ae2e061dd131428cfd6d' }
  'win32/gd'    { $checksum = 'a7cd051a47a7a010a6475783d7fa22cc6429415eeee29a330a127dcb3883d470' }
  'win32/gl'    { $checksum = 'c2f350e75c9c4224e608f08c62752ba1aafaf037a06307dce7303b69a0f19a3e' }
  'win32/he'    { $checksum = '8dab1b15781fa7d1563edd1cb56a5c7a6df24d068dbf83b4793c39ad565596e6' }
  'win32/hr'    { $checksum = '7753217274cf31f1772aef087915026cdb7cc85fb36cb5cb888bcf213a191bc0' }
  'win32/hsb'   { $checksum = 'dd0ebd5929620661586e2be7b205db1d146143dfb101dd57be8cc94d37bef4f3' }
  'win32/hu'    { $checksum = 'e3897846602684f60ce7788ab38eb64f8b181262d6114a3f73c7802081bb0d88' }
  'win32/hy-AM' { $checksum = 'c227d65c4bad7a96c97b431adfea8891db3686d734eaed947eb5676fc05a2e80' }
  'win32/id'    { $checksum = 'a6b455b0662008b82e17f318a0d7aec5333a11fd5008e1ace3fb2ea7019e89d7' }
  'win32/is'    { $checksum = 'c2eb81b68f1b24029cde874f93b0cc1a8f893f9bfe3883a287dbba8b2cdfd0b2' }
  'win32/it'    { $checksum = 'ed196a39f8e9a85a8db59450e19101192d6418e95aab54f5f19f4069ad7481c6' }
  'win32/ja'    { $checksum = '7270aa5ede1bccfc071e7ccf19d390d8c8f7a59c1d7459ab56673ca3125d134f' }
  'win32/ka'    { $checksum = '475fcb747af97f6e644ae21aaa33e8236354d0eb4700dac8be9151a74de5a292' }
  'win32/kab'   { $checksum = '1273a7af969d996bd6f740ee1a7aa5e46025ced151f26c8fa39bda7eeb3d71d2' }
  'win32/kk'    { $checksum = '43321863464ef8f3ee98242d483ff8aaf27114b34b192cbf4be9486bc26299b5' }
  'win32/ko'    { $checksum = '9cf8ea677550d0a30044736ab7f28afb3b3c465a695467202aa3c773a7b359d5' }
  'win32/lt'    { $checksum = '5eabc66357601dc171d0527733ad8f8b5c2b0afb424268cccf07d151068dd0a2' }
  'win32/lv'    { $checksum = '7dffc09694d058f136093a76b78ffcb4a88c0d3f375cb202043f48b31f5d820e' }
  'win32/mk'    { $checksum = '2485d0b7727d4ab0d2c57934d22e0cd85100d7f95290ac945a65313e2d886766' }
  'win32/ms'    { $checksum = '552b654820f0533237976d8fe95ce3cfef42c22556d2a561ad361d36fd7018d4' }
  'win32/nb-NO' { $checksum = '3a3d88ee05f2ec7424aac1db8e1d8f9c5722daa881205030d989b9e45a2d7025' }
  'win32/nl'    { $checksum = 'ee96f380448fb636d3c3be276e610f66937b1e89ecf9e22fa5bc4e0791435ef9' }
  'win32/nn-NO' { $checksum = 'db4560dc9782a7a012532c93e3d906bdcc783c7afb9d4b8a0f057d0ebab09795' }
  'win32/pa-IN' { $checksum = 'b9898de9dc96b8ebf6f15e4673ae0c1790e9c939df98f6e4df0098339193af6d' }
  'win32/pl'    { $checksum = 'fcaa2d27dc34f9471aae9096186ebd43002dfa4743bf852d0edc65ce9740cc29' }
  'win32/pt-BR' { $checksum = '5a8d9d9827288bb1f6f8ebcca136d408e406f7424e9c1457dc5954927e200b13' }
  'win32/pt-PT' { $checksum = 'bfd7b529014c7cea698f8bd31effdcfe9c00f2a7b47089d6a034745c2cdb36f8' }
  'win32/rm'    { $checksum = '2374167782adc181a6b7bec6d7dbd71726bce3d9086ae397507302151db281a6' }
  'win32/ro'    { $checksum = 'b09fc0c9119ee1a6148a214f8b827c4082448e8a75f8e433ed9da4adf1e1842c' }
  'win32/ru'    { $checksum = '37bd46f07d58f8de2c7b974f9412ec42f9e67d190846b455ada8711bf08c38af' }
  'win32/sk'    { $checksum = 'f89873780df2798771b708945dc5f8ba1f2253e72646715bfc00830cde21a522' }
  'win32/sl'    { $checksum = 'ff503fe51118e9e6cb8ea4525bf8ce9c5c2a75ec7424d148d8811da2c75b7a21' }
  'win32/sq'    { $checksum = '20ae2449c84b4335aa148223f3d0040a75b12e69edcc934ce293a7f32e0f8463' }
  'win32/sr'    { $checksum = '37f8d8d71da920c46ab00d1050f9d00c6a418195972c0969eb5e9986d8b509bd' }
  'win32/sv-SE' { $checksum = 'bc26fc5d6407b6790dec063e9b3736084acec54499754d6b25c79a10737733ae' }
  'win32/th'    { $checksum = 'b37cda2fb9b7f152bfe491f2c5c472d9829feb83f21c91d06ac3b15c2667d62b' }
  'win32/tr'    { $checksum = 'a733c02e6253b6816ca70e5bb9ff711202365a456e3c3bf54fc9c486200c8f91' }
  'win32/uk'    { $checksum = 'a92cbfe80abdc37652bf567f80d2f2da1583b7b719944726f1e90136f6ee96d0' }
  'win32/uz'    { $checksum = '0db3ccbd696a10f136bcea1fb111ed92efaa2d09ff6928ceead69b6e36d939aa' }
  'win32/vi'    { $checksum = 'cc25e58f0434bc4a0b985d2a82e7c13d52d61147b4b077aa98886d3d5c3ff3be' }
  'win32/zh-CN' { $checksum = '063dfe8e05155c541c61a19fb2424fbbc547d8c1ec23f89b62af2670688aee85' }
  'win32/zh-TW' { $checksum = '58a138d8a0e1bbade8cda8b7ac354e8515f760e7ad6e0831987a52776637e98f' }
  'win64/af'    { $checksum = 'faccd631ad3e99e4913e292e275a4e91c68434601c083d9181d1c33e9f940845' }
  'win64/ar'    { $checksum = 'e6d50717807cbbdb8e259a3bffc997aa31216753326364c959356e06a3133997' }
  'win64/ast'   { $checksum = '3009f36d894202dac8de23ee0bb64d098ce8964207a86ede19948ea58dd08a19' }
  'win64/be'    { $checksum = '9ccb2fd115249ae81a2daddee47a8bfef7f8f177d36d7e37e4cad769bcc9ce12' }
  'win64/bg'    { $checksum = 'ffb8f4caf600b97b51696ddeb0f02a93bf9af1c012b6d0e25867c91b62a83eba' }
  'win64/br'    { $checksum = '26f74c90821339f6ea3189002379b557f5808d7296b2b30886d7c717e347766f' }
  'win64/ca'    { $checksum = '64b7cd993f750d8131ed98bc74790f1f1222076628302e7531dce40f6eef6d72' }
  'win64/cak'   { $checksum = '8771171bbd18880807b7910784fc473204bd501509c7bab76b2d80f533fcd4fb' }
  'win64/cs'    { $checksum = '85fd3f1a51b40a3218c186d3b962ec3782951b2a7b62351d39ca15be87c92c2b' }
  'win64/cy'    { $checksum = 'cd7262119dd984ee9d2d03f98ddcd64587b9c8b10e3b31f7314b792cb47625b0' }
  'win64/da'    { $checksum = '817bd9a2243a660d8c966cbc3e51631bd559ecd97e69c33917086a12f9fdca27' }
  'win64/de'    { $checksum = '1c39d05e3ffd698ada0dd79dc6353b643f75d0d037148ab600c4eb0dc7c15361' }
  'win64/dsb'   { $checksum = '7ace2432abcc633622bf2a71d832e43c3206fe84bc2e09fa74587ebdac9e6d75' }
  'win64/el'    { $checksum = 'f0961654c1a06916b4e2dd70d1aa208db3575a978a356a81cfb3aac36390edc7' }
  'win64/en-CA' { $checksum = '55457d8fac57937af2a45ca82ece432f977155e75a02965df980583359c85858' }
  'win64/en-GB' { $checksum = 'b51af011826c298c1299d640f89dd7175daa8e3831afe1df37e899ac21eb61b3' }
  'win64/en-US' { $checksum = '41fada12fbbac9b34d21c011787607e20e3dae681583ef915d5030fad8763b69' }
  'win64/es-AR' { $checksum = '49200aba144ae8a6d5f87502138064d12397bf83c9ef75134c395c115ec2fc08' }
  'win64/es-ES' { $checksum = 'a676ffaa36c1f974e4b28bd9295aac90b4f4423fe00bbdb3552506bc2d906dbc' }
  'win64/es-MX' { $checksum = '0b2176296b911f61939a7f45a4ebb785d3abfbb3e9b2c89371ca1cd8c30b0f5e' }
  'win64/et'    { $checksum = '4816b8002187649f5cdc62f858c2ce2f30c52d8af6a9dea8959d3ae18dcbc684' }
  'win64/eu'    { $checksum = '6989075e0bbf4770b7efefb768b2a9e4c663a82c6a882926074dd5cb767da79c' }
  'win64/fi'    { $checksum = 'aa513f893ed44615c5971c71244c1e882f6208b2e95a4836c6eb4a59be37dd5c' }
  'win64/fr'    { $checksum = 'adb6ebe54499e1c522e2d432032349250d473b3aa9242705b5741105341e7f7c' }
  'win64/fy-NL' { $checksum = 'f713e65e1c1e41f4ffe33b1c1cdfef6d9c9c420782a0859def65b0d43fd11d48' }
  'win64/ga-IE' { $checksum = '6ac5ee5dadeea2f5d9ca4bbcc078cb0999b0f3009c3fcf8fbbe320fda610fe87' }
  'win64/gd'    { $checksum = '2e4177bfd03bb6110434ad93cbf099c8962c114f4ed564dea6ca9b4b20101647' }
  'win64/gl'    { $checksum = '226be8ba91f8bfd5da81ae6a794f3afd483c055bbd3f4295bf16466b01b67417' }
  'win64/he'    { $checksum = '9269850dc33c1328b34981a77cf4b7ffa03b7dfe199f09a4360a50882d1f8fd4' }
  'win64/hr'    { $checksum = '8e02ca3452297deab9768362790a93c7c2558b96e446c24a02f985acf89ed2da' }
  'win64/hsb'   { $checksum = 'f325258ee3265e9b9d334800884c9ca59feabb9d8f058c10adedc0d65276bd5a' }
  'win64/hu'    { $checksum = '69621a0dd4af44a0af730f557d026d63384b189d851b29dc2a939441b094cb47' }
  'win64/hy-AM' { $checksum = 'c07247c53f90856d833a2a0afd4cb9b2751a8a1079e2502afc020ff7a6113502' }
  'win64/id'    { $checksum = '147094dc8af19281bacf443c00ff04b50445b5e3934745de866cc48d89e3b103' }
  'win64/is'    { $checksum = '975fe3e9373cced7cfbaaee9c44c4e5255fb52c42f2982bf5e9a8a931115bbe7' }
  'win64/it'    { $checksum = '0e5242a60736aec023293d3a2074712a43a697f1bbbb072dd27cec0eaec3ee53' }
  'win64/ja'    { $checksum = '18af94d5f4e57497d16dbb5441279fa01010b5a3fb097e84b4ff2657006b01d6' }
  'win64/ka'    { $checksum = 'afd8ff133e99c2c151037edbfbb22baf2d005ff7ff6277d0f8a04cfb70499072' }
  'win64/kab'   { $checksum = '08dcdf69059b362148d41ef0c82453b4081c2cadde872438ef16f205ef0f16c7' }
  'win64/kk'    { $checksum = '2d94cec3124b0c498463c81c73b855609c4fbeb626ef1dee8b14ce20f0cba57a' }
  'win64/ko'    { $checksum = '2ba9d1371a6ce3b0e8693264c87bac376cfc840fedfa9bc3322527fc88f6c8c3' }
  'win64/lt'    { $checksum = 'e9e6b8b3b9587686b3978c1bbaecdc3c841a4034dc0fe2f652c9d2f05625fa58' }
  'win64/lv'    { $checksum = '495f5dbeb866fd31fc50495134cecbf7ac2d19c7db853d09803a7fa603083dcf' }
  'win64/mk'    { $checksum = '0bcdba496af5328379027ef846473bac1942fdc1756fae8540a79832c13904bf' }
  'win64/ms'    { $checksum = '10d445329a449cd664306e9b4037e8b6e1f2d5527d2f3689df0daa9e71db4093' }
  'win64/nb-NO' { $checksum = '465d87b0f5454ba94bf68323aadc735234d792f0993c5d3c95d341083c9a58a5' }
  'win64/nl'    { $checksum = 'a47508671fff24f6d47a3f3b96176efa6a1db3b823e95967886924ea85ea2185' }
  'win64/nn-NO' { $checksum = '2486931565873c1d037fa3121817e84f8aee65fd9eeec0f12d4aa3bce48a67fb' }
  'win64/pa-IN' { $checksum = 'ac8e7dddd9fdabbe157f56a7dad01206c200573994e8845030638c3b2a29a882' }
  'win64/pl'    { $checksum = '1e0109599a6a6fee0d91c16f237d6c2b80615f3af975403dbbf3f309f6d237c8' }
  'win64/pt-BR' { $checksum = 'abbc2f9e5169c377235ca23cc0151a2319ace1cb19fdd9e8b4dbfd988add3a79' }
  'win64/pt-PT' { $checksum = 'f3375e70da47802c16b0862f4d3641641e85ffdf43aaaba6b2468f0ae443ca3c' }
  'win64/rm'    { $checksum = '63aece33f1c222ecebe8a6d529aa08a1054f72a182451f489c7728868c5f6351' }
  'win64/ro'    { $checksum = '288e3ffa814ca0a05de2a35bb2068615feb44348f5f3465aac45aa38e3c93c7b' }
  'win64/ru'    { $checksum = 'd6aa5e70f0b47ee130c5a03b6911fd10c0c88d07687c420a556243df6b314088' }
  'win64/sk'    { $checksum = '43b5fdd557e75bd32a03da3192598d3eac578cfbb3a2990cf353860455ded447' }
  'win64/sl'    { $checksum = '0c80a70c8350e0522b18c95782af32ca0bf3be9a454b5f7b41c63871c6a64e88' }
  'win64/sq'    { $checksum = '7af1a8dce3f9b6190af58d61a09fecc7c00b2b8f553d16977f66093164c5b1b0' }
  'win64/sr'    { $checksum = '17be9f010d6719fd0e7c337eec398053efa6fbe54aeec64a3485a1f236f60172' }
  'win64/sv-SE' { $checksum = '0fac2cfa5122fcd849a25d08780af3a59ae0fb5ff649d5e1db6a79a33161b3f4' }
  'win64/th'    { $checksum = '9678454d28c5b53efcad48fd3463f9c80b3cb9f807e8ca4d00cf99f62fade64c' }
  'win64/tr'    { $checksum = '3bb2c8f873556da410a93b26daf5c8b26cb16bea4322e2cedffe6d5d574a0c65' }
  'win64/uk'    { $checksum = 'aeb28bdff93b2a55458aa61d31308918288d70737f1c7dd4c77c055f4248f283' }
  'win64/uz'    { $checksum = '68acbf49062e6f6d77d132f5928ab35831ae3ac11950007b7093093dc5783a74' }
  'win64/vi'    { $checksum = 'db21300a868db4436c010e51901b67de86587740a80468fe50f90e03f0086e03' }
  'win64/zh-CN' { $checksum = '92eabc5c00ed51d9a0441c64aee6c215fe0cdd25c71531084079aa5962adf098' }
  'win64/zh-TW' { $checksum = 'a198c7a1f40267f5ca57d98e61d426b6f8b8dbcd15f5f97d8b4d806ed2079846' }
  default       { throw "No Thunderbird Daily $version installer found for '$arch/$language'." }
}
# </checksums>

# en-US is the main build; the other languages are its l10n repacks
$folder = if ($language -eq 'en-US') { "$build-comm-central" } else { "$build-comm-central-l10n" }
$url    = "$baseUrl/$folder/thunderbird-$version.$language.$arch.installer.exe"

Install-ChocolateyPackage -PackageName $env:ChocolateyPackageName -FileType 'exe' -Url $url `
                          -Checksum $checksum -ChecksumType 'sha256' -SilentArgs '-ms' -ValidExitCodes @(0)
