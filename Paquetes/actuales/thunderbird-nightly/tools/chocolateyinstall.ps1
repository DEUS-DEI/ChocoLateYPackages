$ErrorActionPreference = 'Stop'

# Fail instead of reporting a successful install that did nothing
if ([System.Environment]::OSVersion.Version -lt [version]'10.0') {
  throw 'Thunderbird Daily requires Windows 10 or newer.'
}

# One nightly build, in its immutable dated folders ("latest" is overwritten every day)
$version = '164.0a1'
$baseUrl = 'https://ftp.mozilla.org/pub/thunderbird/nightly/2026/12'
$build   = '2026-12-19-22-52-28'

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
  'win32/af'    { $checksum = 'e2e5d25b3a8a735ba7fca284be3a186222efcc161b8f162ef84b797745564383' }
  'win32/ar'    { $checksum = 'a5f110b687b917d973b8755fc5b8cbfd54fdbabe43c66f70f7721cd1d42ac432' }
  'win32/ast'   { $checksum = 'c08e0cf85933374d886e34253ee64607532d16b6b3ac970d0605af63121c98b0' }
  'win32/be'    { $checksum = '02695bc387b55111cb2bfc42e7583eca27c89210b9779ddff4862a7c941c058e' }
  'win32/bg'    { $checksum = '3d4829b852b9ea4d78b06b49c08bb51f5ff9500cee5344fc961aafbc1ed1bb6b' }
  'win32/br'    { $checksum = '7ae2902619eb51c13f57f3770e4ff1c07eaad9e96dfd52a548e2473cc891c7e5' }
  'win32/ca'    { $checksum = '6cebb1b287e6467216091cc55ad0ef5dd5f03e334ff023566e4af3c276bbed13' }
  'win32/cak'   { $checksum = '3f44e72870d016bdf1e9dc14e25c153388ad6074c17e6ebc82d4602cc4ed464f' }
  'win32/cs'    { $checksum = '09496e553d3e5031797dadcb1c552d5fdef75da3e9d2dd923472a068a49a5b78' }
  'win32/cy'    { $checksum = '6e7e71ee00cc588569c8bf4f1e278ece541b11a5b1c280f4927e0c55591004bc' }
  'win32/da'    { $checksum = '5a78be1718a2481a5f7f94b5bc8164246ff7063cf78f0a067fe6ed8b61e03c20' }
  'win32/de'    { $checksum = '66ee2dcf6937d2986bd3b8b28c05e0cb34e259b9c79d0320ace716d7f0c61762' }
  'win32/dsb'   { $checksum = '66a423b97c2458660c04fa15551ac751db6386833e1db210ad43012ad0f6e1e3' }
  'win32/el'    { $checksum = '7f22843f43713d42fe2b4d8c611899ad3568842142dcb91221400878616f64e7' }
  'win32/en-CA' { $checksum = '9bc64ebb4fd5dc048c04fee03a5e8b50d627b1ddffe3c9ade3c0a98de4df58d3' }
  'win32/en-GB' { $checksum = '9ed1ce70af0f58107e170a84bf7f63dbfe645f078979fe6caafac4ade99aff16' }
  'win32/en-US' { $checksum = '11e5553bef93c1899a7eca0e70e9b651ed2b8d1437d09b08a8043f618cd26578' }
  'win32/es-AR' { $checksum = 'b0bd96d457009c301c80ae5fbad2a186f2fecc8b7f347a500df189b3e5e0f490' }
  'win32/es-ES' { $checksum = '2866f08e5f2076acec347d480df2013bcf89a322e3f7cef2689059d1054f05a7' }
  'win32/es-MX' { $checksum = 'acc57d7862d2f290122495de26fc884e9ad5cf023362c4ad8197e4ce590994c0' }
  'win32/et'    { $checksum = '9f07f6247bb61a6bdf55d832e4155f3cfea7a5d2b2371d6f480ba67c51c2471b' }
  'win32/eu'    { $checksum = '6a4b864b8494df8f7b14a4aa8b7515bfe755d022bdee3af43b82d8eb9d79d583' }
  'win32/fi'    { $checksum = '09575b1eb0bd9cf2e8a6553ee4b2efcea554d440a0ec3581cfdfe66ee8b5e18e' }
  'win32/fr'    { $checksum = '094a03585252a531d42d289dc690f186d207b1d92b1a02f2226baa27b86ee441' }
  'win32/fy-NL' { $checksum = 'a163150d13ee873756019f145d2752a24bb4cd7c8f142fd08a6e7001de15cca8' }
  'win32/ga-IE' { $checksum = 'e165b7663bcbe32d5c22dd51ef064f491dd279223a84ac86a0f3150c6473c661' }
  'win32/gd'    { $checksum = '3914d669aeeff4d08a9ef9c49f06b1cda95e21c88caab649ad39bca3fcd009a8' }
  'win32/gl'    { $checksum = '96e4de1648d3caa7776ee137f498d75553bd269eebce41a4416c3a56b1f5ebff' }
  'win32/he'    { $checksum = '71520314299f00fbb8ae779341f52da2d8887b028d6fb87fad59b310f5716f45' }
  'win32/hr'    { $checksum = '86179137701bc3cf2737aa4618b26f45ddf73bc33b8e4518a7304a1546a6d9f1' }
  'win32/hsb'   { $checksum = '8d4bf3397291af51f5c50605d0d288f128fe77da8d51e742cbca3f2810bdb9a4' }
  'win32/hu'    { $checksum = '02c122ed362b33e2277304d679f2f00d9658ab3f579a2cbf4e2bbf12f5329060' }
  'win32/hy-AM' { $checksum = '68bc373ec89c42a41d176d5ce019d39574bfd661201358151d38c35a35f43f1e' }
  'win32/id'    { $checksum = 'af2cee2a8225980f29dee2848dfcb2068480ea37a4598054252b9bfd37b22225' }
  'win32/is'    { $checksum = '6f1ccb3f4ce684611e7fb80d7b91bb164d31f1239a2856187e9fd5ffc4ec27c6' }
  'win32/it'    { $checksum = 'd97e66041a8762b253417f0366c061d58b2dcd2ee3457ae05daaacfa8559ec51' }
  'win32/ja'    { $checksum = 'f991dc0ee3719168942b0d3eab001896ba6beb1a555724b26393feb43c8ee746' }
  'win32/ka'    { $checksum = 'd71a13df74d5e041f4a900ab6e77d235ec1f442fb58e78c6a3d0e82952e277aa' }
  'win32/kab'   { $checksum = 'f4e30f657f7ae64c6a4945f23d1b431f37862cd44e9cbbc72dd89e7b845d6c78' }
  'win32/kk'    { $checksum = 'f4b1b3ef4fb559bcba3142632f43be684136af189087aaa2185bc63166243f00' }
  'win32/ko'    { $checksum = '6cc72562a62036d8e4765fb00ed4cb2bf444a42ddd066cfed218e82cd2782a3a' }
  'win32/lt'    { $checksum = '25ab42c934807fa1ccfff2d143382abe6bc0abf72ed2129c49b4ed0e16d07f4d' }
  'win32/lv'    { $checksum = 'd6a8b0a58b7edffa625ab309fe6a6e541d7a5322d72caeb6933369e5990403e5' }
  'win32/mk'    { $checksum = 'f30ff8e87f2f3787aca8fa2014a551bfbf939a9c5cdfe20b6b04c3efa88e4187' }
  'win32/ms'    { $checksum = '33939f35992f052bff388158ec0c49dcb88f49a42fc4a6df6dd92e8bc7b164ab' }
  'win32/nb-NO' { $checksum = '77e4505ab6bc3e9c6fd09a4b00d08608b299df59994e79c9404a620cc85968dd' }
  'win32/nl'    { $checksum = '52d16950bbfc715a7b275bee30e9f35c56c54c1a3a6afbb1f68ec70d5fcbfdaa' }
  'win32/nn-NO' { $checksum = 'c306c9ec61bc256b5b25388fffdca75acdff85674008463ba3c83ec5536a5b82' }
  'win32/pa-IN' { $checksum = '8c7fd0383fa42faac78e79835f31686a0f0e7eb59d70944b7e4828a62bf8f231' }
  'win32/pl'    { $checksum = '350e84f86d171f64293de35d162eb3556b6312806fab8afdef5e8c71601752e8' }
  'win32/pt-BR' { $checksum = '75eb6146b7de9df884d2bfaa3ba8efbccd0dcc0f026423f591ac600eb1ed4556' }
  'win32/pt-PT' { $checksum = '398e37bb0ad8b5d9931b4114f8f26515851fb45914da0ea0bf9eb06f6dd5eeb9' }
  'win32/rm'    { $checksum = '63ff6f637078fb20b8399f1cfe0ebeac09361bee49b2b466e63e1ca8ba637526' }
  'win32/ro'    { $checksum = 'f2111b2960f4b309be8253f08c9fa096bc48b62eba05efc47c2369a7226a98e4' }
  'win32/ru'    { $checksum = '502c0776bc8f0fd7c1a14ee0da94bf41a8c35bc750dcc04d917813c57bc60e44' }
  'win32/sk'    { $checksum = '6d3d08698b7ff95826dfd3651be5bb5d6d39c4afb97332cbf77f52a8b33468cc' }
  'win32/sl'    { $checksum = 'ddd900f0df441b509e4d5e3338198f5c1ae54885eec78e28c470ea7404e64162' }
  'win32/sq'    { $checksum = 'a922c02b8c4c682f852a64e9cce49fe4e6a8c5df37d88be418eb8408444182b7' }
  'win32/sr'    { $checksum = '4d684a58f285320acc3e77f26df2aecf2a94c7c7e8e36dc24b78ec681fbc1664' }
  'win32/sv-SE' { $checksum = '74c08dc848e7c3d7f914c72d3dd5be7208b257e25e9132f785af2bf7456c2a00' }
  'win32/th'    { $checksum = '01a87fb96c6329a3246e7fe3f00a82c7bbdde355e8606200d7e6dd4d7f1f6a8e' }
  'win32/tr'    { $checksum = '7c16721159bb79c9228554eba2965a087df5619a51881d26e7706840647b12d0' }
  'win32/uk'    { $checksum = '972c28d01869c6bfae51d3c7cdf1e994ec8f4efe4df48511c5eae8d0f246d956' }
  'win32/uz'    { $checksum = 'c8800875b43ab7a78057984eb799e516c665604485dfeba97ae555348d85ea18' }
  'win32/vi'    { $checksum = '0ae5d0550859e4dcb6bfdb97136206e6ac1d16b2d9e1e73115d4c3cf6e446cb4' }
  'win32/zh-CN' { $checksum = '1cc90dbaeeaf2adc5334c3a0462270829a92f39784daf76f213ae6404755f3c0' }
  'win32/zh-TW' { $checksum = 'bf538332792fdfd346e165b13764cc788547acc3c5c9a60b6d33034beb170fdd' }
  'win64/af'    { $checksum = 'e3a5ab17816ee6c34a41d155169f686ceaa04bb53d4507b8edfc8cebd7e78519' }
  'win64/ar'    { $checksum = 'fbf5c15cc9c47495aee36a433b9e0787f5557fe03a6e3fb97559d5077e100193' }
  'win64/ast'   { $checksum = '9647833e8fc017681781f03e267df47f666169bb20e0dbc1dc563ac95857ac3f' }
  'win64/be'    { $checksum = '9526412ad065dcba9b1b5888cee18c2df418a7839b171ea720ac5463e461a499' }
  'win64/bg'    { $checksum = 'fa42cb18f1a44027e7f32c50d945b4006b4ea7dba35273db8ecde0b28a2530ef' }
  'win64/br'    { $checksum = 'c49bf7f231259b5cf58df5f4e040c03131b0c3e0ac9a4714dbf99c33fef6a8a3' }
  'win64/ca'    { $checksum = '3f18ece139587d864928d25bf6271032d6d75713bc4ef9930118c695b431c8ad' }
  'win64/cak'   { $checksum = '48a413058c5ef6334e5c1c9b7084f55db30f5f3c2a5fade496b276d39bc547c8' }
  'win64/cs'    { $checksum = '6a5188dd6e56704b8c634609bd8769cc6a1fdd8b2273ceb7fd840c4d8cb6b65d' }
  'win64/cy'    { $checksum = '08977ba37d1ab5cd356c1c7aef94633aacb65f37f580a215fa3329eca1474d50' }
  'win64/da'    { $checksum = '57f12699f7126a679add52c64ed4197cfc46aabeb3dbc6023df8593894f11952' }
  'win64/de'    { $checksum = '61adddfdc7463e37f7d3294e485b7834aeb8a7a43d8a77b1ce2d71fa5d9ba0c1' }
  'win64/dsb'   { $checksum = '151841c47164c1de45f97647ea2800b0f250ea685da3d97a858dd5cf98b2ffa3' }
  'win64/el'    { $checksum = 'c425af5e7209d93336606b55af1c83b10ef94ef1336e59116a254e0fed0e0d14' }
  'win64/en-CA' { $checksum = '83aca7699c07b076e3425fb89c1ef186192295b50cf1aa723c67e30983774864' }
  'win64/en-GB' { $checksum = '4f169a2d79f2e48ecdf1a495cc04a95ee01b95b70fa0adcb39aa15dde0010c79' }
  'win64/en-US' { $checksum = 'c2e9d69e9f96b147bfaabe1bfa2bede14422957dba9725eb74176bfe6534bcf0' }
  'win64/es-AR' { $checksum = '2bde8ce6281f2668961ca6dfc64942255217da9a1c0e7479824249b7c075fa02' }
  'win64/es-ES' { $checksum = 'af2efc254b93c331a87a9d7e81a300f85a30e7d07a87e8f2773d3f6194de1a3b' }
  'win64/es-MX' { $checksum = '696d951406b80d59f2657520747c7413b01640f7b03bf46317d3d7d236106dae' }
  'win64/et'    { $checksum = '2583c7a04c6925d2cc107bc8cc04515c4c0c6aec039b44d6d0fd453ac6c6120b' }
  'win64/eu'    { $checksum = '8d958ea34b6c39b11b8d4e4a4329c972755be263d0e5cdfa11b1d1c61aa1fe9d' }
  'win64/fi'    { $checksum = 'debc1a0b7bb3e104d6c84f67fe2922c45b108f9de5338baeb322519c72df4099' }
  'win64/fr'    { $checksum = '5bb6b2e64a529b1fab419b45a671156fb4838ef51a2cf68287c3e355322c3b4c' }
  'win64/fy-NL' { $checksum = '4b50894c14c0a3634e5904cc1d332abd99dfb95a1141796fcb27a5f9e49cacc2' }
  'win64/ga-IE' { $checksum = '93fa20aafcd27277de854e44afd4d0b108cde6cfc2a14dac424343b275814552' }
  'win64/gd'    { $checksum = 'cb0097c8ef012406233befeb79173c80cf7ed818c643fc681626956a84433bfc' }
  'win64/gl'    { $checksum = '10f34c6df4c4beb77f00457a37f27c9b07b0c1272820529f048be5eaeb172e6e' }
  'win64/he'    { $checksum = 'afbdd7e69d54feec101d509b430f59f0d62798d467f63671b6dbdee54d38b3ae' }
  'win64/hr'    { $checksum = 'bebd950ef3e76af1dc12d943f687e4a3beebe84da27b14314294f12a6375dd4d' }
  'win64/hsb'   { $checksum = '8ea4bcaa355343587e3ca9b59f0fa61d946885ec8aa0da4b753371a20d092bdb' }
  'win64/hu'    { $checksum = 'da0fc58711836a11615a9137fe34bc9ab7cac9c01fae011ae30562dd7ca922d8' }
  'win64/hy-AM' { $checksum = 'e53abe9ae7a95dfdf60ce2abd57525a7a066d0e332c4bd5c5555ecbd13b8a472' }
  'win64/id'    { $checksum = '60c081fbd95a1a8e443caee74088452dc8ae55c5fcff8624f48576e3390e799a' }
  'win64/is'    { $checksum = 'd10f3d02598d763038e0a151cf6db670fa89b5d0b0a74a69150c9327d0d7025d' }
  'win64/it'    { $checksum = '5b4797654e5c0fdc339fb15609e4f0eabbcb2d74b6a2f4dcd42563fda93d4460' }
  'win64/ja'    { $checksum = '00a3af8b0899015424a2f8f5e5fc26aca1791d1991828c1623fa71c12ec01d27' }
  'win64/ka'    { $checksum = '5cc6aebf2b35778ed0a84dd8ddee26017c938fc3a007d1f4bc16ae050efca9e2' }
  'win64/kab'   { $checksum = '38f56851d52c1705e93a79143f81bbc91d110e581e12ce0c052443924eea5602' }
  'win64/kk'    { $checksum = '67f7aa4aec48bb0785a8d5e357b80ace34759ea6efd2ec363e68b028dea61a03' }
  'win64/ko'    { $checksum = '4a1536a4ef4d4166593d07e9feca40e0d958c5c1c8eca398e90839490ed39fe3' }
  'win64/lt'    { $checksum = 'dceed7adb2a09be2cf28bda019d9fd4a7fd29ee620507457a03648500c68af27' }
  'win64/lv'    { $checksum = '5cae947e283e96b0b52a5f61a5b4842e263670ce960a12f9cabc917ba1b137fd' }
  'win64/mk'    { $checksum = '0311a0ae49b9a4089b001c1ed009b9f88e1a4b612c0d4cb003dc0a1275f7b295' }
  'win64/ms'    { $checksum = '3f69f663f22f1afe41c6057c9b95a4767208ccad4a31d94c7635373a47908fbd' }
  'win64/nb-NO' { $checksum = '9020787f0afda63d88536816d0e1811d9f52959583649f658a7ea78051bc6f83' }
  'win64/nl'    { $checksum = '634ff025dad701c044526ed418878d5d9e9611c2ced4fe866681012284262540' }
  'win64/nn-NO' { $checksum = '0481d910a8d27069d07c0b6bdfb89afba98ac1dffe0a8731cd8012d14b4c2eab' }
  'win64/pa-IN' { $checksum = '07982f8593d2fbd5e50582dacc999cbbe21c89f11cf2b5b99f23df4acde4fca9' }
  'win64/pl'    { $checksum = 'eeeb5aa1b51170fd56cee5a689829e9fbe69b9f4d775117832c2b3a106aa3342' }
  'win64/pt-BR' { $checksum = 'df995fee5d92f3a13d7b6114257a399f1b49509b25ec83fd1ae9dcf31f149045' }
  'win64/pt-PT' { $checksum = '22a0b53950f8a39a8c63ee48b966b0dbd824406e4481a4af68490c97307f0d06' }
  'win64/rm'    { $checksum = 'cc90f8b314771e6414aef44ce63f6810c1f34d863dd778de80242d9ec4cf7f5e' }
  'win64/ro'    { $checksum = '7357fe0a077352cf087dd888640b75e9ee8865c61d165a2c21d65f255165ad68' }
  'win64/ru'    { $checksum = '1f1e9f9f6b155349f3e6f5f3b28fc3785d786e28c2742d7abccde19a52c592cc' }
  'win64/sk'    { $checksum = 'c625fcdd705993f358f094fe9b6c6a930aabb17b193b62999acac765c9bccb40' }
  'win64/sl'    { $checksum = '0be4e3185c6a1164ce2447a0ca019284feef6e80d178470014338d9e2e37395a' }
  'win64/sq'    { $checksum = '2dd5b3a2bdde3db5180a7fa96c2a489d22b262f6698070d10408457998dea0dc' }
  'win64/sr'    { $checksum = '5bf542811263565d644ef4aa518a66d08093cd50e40670406d0513678ab3d2d0' }
  'win64/sv-SE' { $checksum = '89de7687c385011b39ceba0d6e11a3dae8d1deace0495ec7b7e23d5ae54ffc1a' }
  'win64/th'    { $checksum = 'b759fe6c0976d2edaec99088e497ad286b9e1dbd9ec1ee5ff706309ebf9a197b' }
  'win64/tr'    { $checksum = '505e729e9bac8dd54a999b000ae6ed728dd8333198079ef26041185a3b3cd087' }
  'win64/uk'    { $checksum = '5423e3a450dd9445dfe13135576e82bee516de0ff5803f1711f5fd17f7837d4f' }
  'win64/uz'    { $checksum = '7be33df8fd3e6b81e80f92a303bc92ffce849db235e7e9465c7d24dc059f44da' }
  'win64/vi'    { $checksum = 'a730474a71c0a408191b983d8ab7ecaf8e454e30e71920a0a36209a70fcd0969' }
  'win64/zh-CN' { $checksum = '0391a1672eae9ee86b6a15feb65c4ab6f886cebbd7dc400808e9ea95b4d7e6be' }
  'win64/zh-TW' { $checksum = '1b0ddb95a4f4abcdacb9df07c98a0d485458f031a56cef89a3bda1ee4799d9fd' }
  default       { throw "No Thunderbird Daily $version installer found for '$arch/$language'." }
}
# </checksums>

# en-US is the main build; the other languages are its l10n repacks
$folder = if ($language -eq 'en-US') { "$build-comm-central" } else { "$build-comm-central-l10n" }
$url    = "$baseUrl/$folder/thunderbird-$version.$language.$arch.installer.exe"

Install-ChocolateyPackage -PackageName $env:ChocolateyPackageName -FileType 'exe' -Url $url `
                          -Checksum $checksum -ChecksumType 'sha256' -SilentArgs '-ms' -ValidExitCodes @(0)
