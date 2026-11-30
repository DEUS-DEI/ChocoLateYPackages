$ErrorActionPreference = 'Stop'

# Fail instead of reporting a successful install that did nothing
if ([System.Environment]::OSVersion.Version -lt [version]'10.0') {
  throw 'Thunderbird Daily requires Windows 10 or newer.'
}

# One nightly build, in its immutable dated folders ("latest" is overwritten every day)
$version = '163.0a1'
$baseUrl = 'https://ftp.mozilla.org/pub/thunderbird/nightly/2026/11'
$build   = '2026-11-30-10-29-50'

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
  'win32/af'    { $checksum = '0432d394340a3d3ce6321533f5fe3b24ac60ef71c3da267af60b89da61e77516' }
  'win32/ar'    { $checksum = '37b10bf9839429e2faca2f0ebdb53b3633aa4125834b863bb97d4ee2d328eb99' }
  'win32/ast'   { $checksum = '86ecb70d5e1e38f822bb640b3edade7b5a91118b8fa13146ca484058cabac802' }
  'win32/be'    { $checksum = '17381ce9b9c8b350325f8c5b7dc9ca0948c40bcd2ab39fc798985cfd7e84f77d' }
  'win32/bg'    { $checksum = '42fd52e9876b3542dc0b702cf447e0b74cf992c832ec90d8e2a073c4daf869a6' }
  'win32/br'    { $checksum = 'bfe809d41e3f496f71ef340f93d274a570df368507042ec7903aeba9cf120938' }
  'win32/ca'    { $checksum = 'cdd121cdbad3bfebf15ce64b8b4fab3ab83047fb1e18ee6c91a7e52dce6c2313' }
  'win32/cak'   { $checksum = 'c0d5b51caa82c6251ce732ac736b2f1fbe444de8a2025881f7c60b153d72b07a' }
  'win32/cs'    { $checksum = 'c4c5c576a5da6d247314eeeae7d28d2ee006ff6a06b13c31bb39b74cb186d6d2' }
  'win32/cy'    { $checksum = '6570951fe82176f2d0af20becb336d0e05a1a01755839939ca0b938555cc0000' }
  'win32/da'    { $checksum = 'd3298a10fd74aecdd36db38cc08b326b9836a97889cdc9be496bb752470c0356' }
  'win32/de'    { $checksum = 'cc7ef47aeb183ee17d58c6398cb7f65c749ba7c09bc1ae35b9739d4dc0e41f39' }
  'win32/dsb'   { $checksum = '3713ea42ead9908e7faa8a414e66fdbec060c7f3748b1ca4dd1959fa14f111ea' }
  'win32/el'    { $checksum = '6b33a0b1639d6963f59678f47a40382d7cb7f1dded9bdfcd721b43e84800238e' }
  'win32/en-CA' { $checksum = 'f19ac48345758b8de8291473af6d83e26f07baafa1ead031ea66d93f24986cfb' }
  'win32/en-GB' { $checksum = 'c1a413f3b2bd13ae41c67a5e24eddfd65454641d82b536826aa8a629ef56f00d' }
  'win32/en-US' { $checksum = '9d94243b8d6644a6360ab1e574d67a74c93c2397f606b063024ff04d54c6de85' }
  'win32/es-AR' { $checksum = 'ad58f4064e0d59e17937688f1fbc8054e2b064bd44045bb9168410c51e7c9fc6' }
  'win32/es-ES' { $checksum = '84757a78c4cc11e419b83809da273fa1eb257f80d878c314197a629bf045268e' }
  'win32/es-MX' { $checksum = '3140ff97491d41eacaa5f6d7dfe94a6af2073750351c31f6aacdeed3d702e757' }
  'win32/et'    { $checksum = 'a96f282cd6a466e81207f0ea7afc70232cce5401b440ae2f7984080c3ce52c7e' }
  'win32/eu'    { $checksum = '3534b8717a4378dc2d35c79de3a426dd62b66739d1f9d0a036c3f159db268b05' }
  'win32/fi'    { $checksum = '4204c388be1918466f75205afacfb123fe2e45f05a94e455003dc5f32af5d8ff' }
  'win32/fr'    { $checksum = 'b3243d00c232afa06400eb5144d3a8dd8d85ba84365b51656d3279b8753af062' }
  'win32/fy-NL' { $checksum = 'd3a0e9da857bc14a9236655ade4fdf4ce4274fa789b3ddbd761f3e8bfe00ba41' }
  'win32/ga-IE' { $checksum = '9a5f6e65d9eaf37f7f4d61a33f08ab72337568faa58b9d81c4b1f0465e52c542' }
  'win32/gd'    { $checksum = '83b9f8182ed897607a810a53a6a1ef6fb5ded296c36938d5c280bea9adcd38a3' }
  'win32/gl'    { $checksum = 'ce86c27e0c7d3e9e9df3faf1f58e000e5114e87e99e732fd114c5695215f5076' }
  'win32/he'    { $checksum = '8b22d9c06758bc7dc2017be748c24cc6bcae5edc3d79bd076231d0019fcc4b8f' }
  'win32/hr'    { $checksum = '9b4860776c84b6a55b675219cbf6d4d385c84db95481d3d1fa81876f016628ff' }
  'win32/hsb'   { $checksum = 'c4666954c0a0544fe2b772c180061645c0c7f83f4a7e39710a0ac611db09ec83' }
  'win32/hu'    { $checksum = 'b454aa3731b850840c35fefa79907212da18e8973027e8b6c536f1055dc925ee' }
  'win32/hy-AM' { $checksum = 'fcf0a2dba441f009e7e93170ff6818cad746c7913bddea20eab6810f93dd19f8' }
  'win32/id'    { $checksum = '51b0d081d86515794e010a845803f0d26867a9ccf9c954c7fd19f3846bf0a427' }
  'win32/is'    { $checksum = '42123d7852336f12a79a774fea0d3082106a2dba695a68616c829eb24af8f1f3' }
  'win32/it'    { $checksum = 'e96e90b0d7267755f435150131a36233947fa6806b9fe83e411ace3ad8c8a18f' }
  'win32/ja'    { $checksum = 'd5c2596b85d57b6713f05bf6498aee0db79e705a01626b959060277a2885805a' }
  'win32/ka'    { $checksum = '5d15c78318e53d46d081effa4227eb73a6bf9de0f44645776f1f6633912baec3' }
  'win32/kab'   { $checksum = '314b13513f02f068a33f874bc2aec36fd5a5d90d075d7765c7c171e43d079f7c' }
  'win32/kk'    { $checksum = 'cdfa5590a7bf47835bad7c1a83a1e830898891c120357d8120a4b9259aae541a' }
  'win32/ko'    { $checksum = 'a0f0ab49398d6045731bb3ed8fd278f84c3a063564b5841bcd37357086f57acd' }
  'win32/lt'    { $checksum = '0beb4933d0e8093a3b0c72039179613e26616b971e45f374141b557f05bc3b4a' }
  'win32/lv'    { $checksum = 'd38ee78eaf1f561766663670a397d191962965288fcca9ebf3ef90279db304d5' }
  'win32/mk'    { $checksum = 'd5bde8f492fc7d3b4fe658cf84f20459426e17f7310b498703e22e1a2e5cb09e' }
  'win32/ms'    { $checksum = 'eb13776c5f017b216bb8cfdbaa4af5c69b241828a0421a0e64081a582c1162d0' }
  'win32/nb-NO' { $checksum = '4e9ee1a22be6d39ef7bd381e325eb8998e97e193de3a485f059ecda2408347ad' }
  'win32/nl'    { $checksum = 'a8a8cf5fcc28689a6a6ed8d5dc074fa2a4ef0cc01eb2ead6bb674f2e0c934b7c' }
  'win32/nn-NO' { $checksum = 'b8324ec45387fe45d9cf90274d8197554fef85cd4f7a8b027707ccedc03b85bc' }
  'win32/pa-IN' { $checksum = '2e44e1d5a9169fd0947b5c19e4dbdc12f1e64a1bca02157292e6ff68ab2c09b3' }
  'win32/pl'    { $checksum = 'af7837e0699e36b6774252bdcfe5bb355029ca72aa75067b6326c5a2f50500d0' }
  'win32/pt-BR' { $checksum = '4d96f7a7c135ae8aa66ef0d79c1e0aab08ded8709b4621bfc94df2b6a1a468ed' }
  'win32/pt-PT' { $checksum = '4dc2babf6d8858861d09e1d92a7be14e9211ac71fa37ec6f79b5e2a0d8b22c11' }
  'win32/rm'    { $checksum = '0b38a2a476d44e90ebf76e9711509e5728c086da8578127b10529055587199c7' }
  'win32/ro'    { $checksum = '697198980a47c2b0a66b188917c6604c28c82f2defbe0ded8ef2f79ff7f060e2' }
  'win32/ru'    { $checksum = '0b1daa14d79a18a1e4799f2eb0f225bc18e8bac0e402f7f4d13f153379960dec' }
  'win32/sk'    { $checksum = 'f59f74c78f97edc45518ac1fdc2c05b24cb28484d37f4ab562020b6830a37137' }
  'win32/sl'    { $checksum = 'b245c46641fcb58bad8867f05070ddbfe80369e9255db0596fb7cd136a6fe7ec' }
  'win32/sq'    { $checksum = 'f3e0ee935c6b6c1919e8ba6fdf1ecaad60e9574ffe2e2edbff7a502a6a97bcc1' }
  'win32/sr'    { $checksum = 'd08fdea81b9c1e47d2fad3679aedbf05690b650ca63f53c51fea9906e0f0b51b' }
  'win32/sv-SE' { $checksum = 'c86d7124a7f4faf24a40bdbe030479402a70da7de39afdf7f19850f399175d6f' }
  'win32/th'    { $checksum = 'd6a124dcf0b0d9204f07942032e0a18bf4b1a8d353456939b73be4fc780050c9' }
  'win32/tr'    { $checksum = '7c916164fb571804bbb6b9ae978fe0dba8d8a0148a59c83adf07d0a45f99ff5f' }
  'win32/uk'    { $checksum = '664300d79f1b4c4cf0891f01a01771a4dc05a077107a2d33699584246649b332' }
  'win32/uz'    { $checksum = '1e3abcfb1559bc10527a1c46ffd62b41516741b9dafa4a5d59934e9c95424b17' }
  'win32/vi'    { $checksum = 'c244d2e1357a4ce957409f4791024169c89eb7615dad692547947eb22c8a7281' }
  'win32/zh-CN' { $checksum = '0c0e0468d1f9c583cd45f01a6e2a5ec4d3b597e40130c5c144863f3425753514' }
  'win32/zh-TW' { $checksum = 'a71d86c5446f7cd065715f367f4d8e722f449b349d27eabcfe1daf2c9f3cf5c8' }
  'win64/af'    { $checksum = '22ceca366096ac4aa009723ec7fcef438c87828eed2c4ed9196eefec48fec4d1' }
  'win64/ar'    { $checksum = '5321e0f095612e9c784c163f63373624eac70f86c799f24f7e76230047d5d954' }
  'win64/ast'   { $checksum = '022c233ed3801e6325809602cfe9eb29b3ac357e63b6b44b7649a62e0c4c1717' }
  'win64/be'    { $checksum = '8073250860784aa1e98a3c1169a298301627bc2568c5856c6f6f7d05e2bfb6c2' }
  'win64/bg'    { $checksum = 'cd9c91b593cda490c7f0e8e668badfa841a6ef1ccf42132e7243a63e3168e3dc' }
  'win64/br'    { $checksum = 'dd82feeae87ca1ccb16a71a1b2d1d93d73001376356eac10d449acc574b240ca' }
  'win64/ca'    { $checksum = '143c307b74dd04896af4add94e648576422de73d383f4251931d72f4911c072e' }
  'win64/cak'   { $checksum = 'd64c68e5c385bdd93fc23c8d2ee1ca2bfc58681640387b69256850a82538d6b3' }
  'win64/cs'    { $checksum = '2154ad5e199c4515d7f7d9817c002556983195618bfd82eedd8b4af06903bb54' }
  'win64/cy'    { $checksum = '2e188fcabce47ff98e66ff7830715b5274bc7232c67b46724da40cdec782b22e' }
  'win64/da'    { $checksum = 'dbad90c71af162e806e41998cb046ae6d3009b39a64f0b6d86b44fba07d1662e' }
  'win64/de'    { $checksum = '3f0378504d83c4c30bc0b3b54ee02028398cd61eeef1554dbf239b30a9a0bc75' }
  'win64/dsb'   { $checksum = 'b88ce3fbd465f10c60116ed2a8a1e1cde63477cac7a3e4479c96eb503ce1477f' }
  'win64/el'    { $checksum = '46e1cd0959f461733122c9568148a08680739c57a8c7660f9362b964cdc797f6' }
  'win64/en-CA' { $checksum = '620e26043d19f3dc05aeb0162735ce2f99bfee47f858fab56158e673a139d4d0' }
  'win64/en-GB' { $checksum = '66d4254734506071614fad3c533bde9cffa9a3d9e88bdd27952d91e97700f727' }
  'win64/en-US' { $checksum = 'd303284fe8a857a49a1a423f214a00830976ddfafe26167655503c067f5ee8e1' }
  'win64/es-AR' { $checksum = '05379ec17ec2d284eb15eb4893ba8edbd0d479353540c0314c805f2a52e6364c' }
  'win64/es-ES' { $checksum = '13a299262f3ae0b849e0207f60dd91387b6c6b56127e841c17f5710caf954518' }
  'win64/es-MX' { $checksum = '213aeeb08e68d2a566d6d928b074c7a10f5130c4705797614303d8210007ef3c' }
  'win64/et'    { $checksum = '4edc53781143adbe516ea1f19a34861c2fae12a6639303671964075fc8617043' }
  'win64/eu'    { $checksum = 'f297e3bcca91b4d9cd5bcd49a8cf6cdea273ab60ac402535954d06158eb296cd' }
  'win64/fi'    { $checksum = 'fcdb971a68e7858dd355969c8b0fbc9a4025d00259eb2ba4fbf215b053ed063e' }
  'win64/fr'    { $checksum = '931a72bcec89ac8a6b81bf9200859c9227499adce49ed60426912433734e9c47' }
  'win64/fy-NL' { $checksum = '885c5fbe031aa79434145ddaba5d0dbf5a590755b167a3d6822a832d6f6880fa' }
  'win64/ga-IE' { $checksum = 'bd892abd09ba553e5354b645392dbc9294d32a8330a06737cc07d3e073f826d0' }
  'win64/gd'    { $checksum = '2469e658f653ee4db8ce5b96c65dcde66865484f3288949154d1d8dc8114da70' }
  'win64/gl'    { $checksum = '618a7e6be27cdb61e1945c69972be98261cb40c519279a6f763f4f5dd17b0003' }
  'win64/he'    { $checksum = '5a167575d58e8871219245d7e0648624574aca6f0a023ea033e90464df5e1277' }
  'win64/hr'    { $checksum = '0c58dc39c30dcf0a1efa7132aa426eb9ea31c3e2c2e389b26ee589cd08e6a5a6' }
  'win64/hsb'   { $checksum = 'fc264e19f1935fe2c6a7905a4d126129accbdc21eb9940c8f67b56273eded3d0' }
  'win64/hu'    { $checksum = 'd321c4ac2878c6689c603df8fde6d2f10597da78736c20ca29a655f7de045a80' }
  'win64/hy-AM' { $checksum = 'f5bdf5a3b20acbe5080e51a6d4d76f5e42b84b0d6ac38e1afa8eb6b8367c4f2b' }
  'win64/id'    { $checksum = '5637c484cc125de096883fa74918f36bc85f8649f5578b597e0d85c16b306332' }
  'win64/is'    { $checksum = 'c5407aa14b081b55bf74eec6729079a3697d9a970eea32e4ef57763fb7390753' }
  'win64/it'    { $checksum = 'b82def6b773f9d78cc234cc819b37228539bf3834587c491af4ee3488441a00a' }
  'win64/ja'    { $checksum = '345a6b9be6c81c26367e3dbfa1085a0089972412d99b9a5fa6481d6fb29e4fb6' }
  'win64/ka'    { $checksum = 'b2c460d6de7736e4ba02cdb6ab56fd280737d0c95f05d25fc8d508c7c0725c3a' }
  'win64/kab'   { $checksum = '784021c64e9fd7884ebdb67fc91471c141fdbe79366b4c6c0aa8d328fbf9d35a' }
  'win64/kk'    { $checksum = 'af2354c272f0befc2cd1940ecddad41cb68c16d6c9a190fe2b0dbc215175bf09' }
  'win64/ko'    { $checksum = '039b1e2b6de5fe1eaeaa736315db6592bbce556589d55d1613c2f946bd2efa7c' }
  'win64/lt'    { $checksum = '27b992b8e00f06cb307947a357075052dee61ec9ad6a20fe5450a33cc3ac1353' }
  'win64/lv'    { $checksum = 'a79dbe0da5bd0655b19111f8a6cec0b4bbce31a3b2ee246b0147b10b92564cba' }
  'win64/mk'    { $checksum = '80d8cba0853296d03c88cad86aead7c04f1d636fc977530c8ea5eaeb23b66866' }
  'win64/ms'    { $checksum = '1aa99e859d6e21646db978e00f2f6d4fa1475c90879704c7f95287e7e352debd' }
  'win64/nb-NO' { $checksum = '66907b39f1c32974d0e99e01e5b27165972cc6aa6298a73452458a98d9c6f7fa' }
  'win64/nl'    { $checksum = 'cd59fed2b709a8cacedad18dacc4c3879a6c889b4cc982cd0aece8f0a677eed4' }
  'win64/nn-NO' { $checksum = 'e298f3f8ca7d33461a7528f508c20daab1c449e4dbd4f74dd7e2f3217979c742' }
  'win64/pa-IN' { $checksum = '9f23f8f6c137873d23e54451a9750c37563571090131909aea082b92c63725da' }
  'win64/pl'    { $checksum = '2df2fece0ab3c69853d446155104aceb9b09f124fe50927ce1db2c5986d0f0b5' }
  'win64/pt-BR' { $checksum = 'c14dc1c8dc298204242f0bfcff5226edef788c8966dc7bfba26e1b3d85771d8a' }
  'win64/pt-PT' { $checksum = '79016413f41f4e2b2ab5d944582d4320478595d54df8f7cd8a4d517a5ab3bee7' }
  'win64/rm'    { $checksum = 'f9e5d3e04c15a0c851a580d5c922599233c919f5a3a4cef744f2fc709c87ea5a' }
  'win64/ro'    { $checksum = '6510311fccace31404b8865e440117bc0c7a2c5725d05279fdf4277a3c10999b' }
  'win64/ru'    { $checksum = 'bdac26dcdf4cac04f17117124cb59b4dcfe307aff0cc7dd3cd064bd6c8eac1ab' }
  'win64/sk'    { $checksum = 'c5b0f750f21cfb2437d15251fbc8cf8efde95c27628821dafcfb96073c8bc5d6' }
  'win64/sl'    { $checksum = 'e58a6069044e122327ad2e78c9f4de4259826d09d7331b92b15f67d252765342' }
  'win64/sq'    { $checksum = 'ad380762b4913fefcfa67eafa8e4cd2e1958ff1923c121bf4620156336e70954' }
  'win64/sr'    { $checksum = 'cb917924edc40a1c0dd1d7600147633ca156c76f96a3d576ef006c1f8b683ca6' }
  'win64/sv-SE' { $checksum = '722ecdab4e6e5c200425448100fe3a26cf26e42a045b2bb934056c683abb0f20' }
  'win64/th'    { $checksum = '2fe9964608fd17bd13686bf5844e48774c8eaea82a6d06aa6aeb288fe1d352ed' }
  'win64/tr'    { $checksum = '0a600c281e89344395fd7fe4a958fdee354594ac88404ee35775e9826e439c32' }
  'win64/uk'    { $checksum = '9bc02d1ec6cd36f80ff1353ce9f807b98532134f7259abd079f53bf64fac08ed' }
  'win64/uz'    { $checksum = '44b63078707829d0e16f22a0b4e8e61785ece975f60d328327c46d52fb140692' }
  'win64/vi'    { $checksum = 'd728c01bde114d19dbbc3c423a748e60c49796dc59fef60a6109480fe0cb66a2' }
  'win64/zh-CN' { $checksum = 'ed851300ade64fd264a2596e040e5e4aa185c6097155ce74b66122b988f95a15' }
  'win64/zh-TW' { $checksum = 'c790862bca0d7a7560161e2cfdc97c897c1c0bb6e353965215ee4efad1c60ea7' }
  default       { throw "No Thunderbird Daily $version installer found for '$arch/$language'." }
}
# </checksums>

# en-US is the main build; the other languages are its l10n repacks
$folder = if ($language -eq 'en-US') { "$build-comm-central" } else { "$build-comm-central-l10n" }
$url    = "$baseUrl/$folder/thunderbird-$version.$language.$arch.installer.exe"

Install-ChocolateyPackage -PackageName $env:ChocolateyPackageName -FileType 'exe' -Url $url `
                          -Checksum $checksum -ChecksumType 'sha256' -SilentArgs '-ms' -ValidExitCodes @(0)
