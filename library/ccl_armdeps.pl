%% ccl_armdeps.pl -- the extensions that `noEXT' takes away on aarch64, written by module/gen-armdeps.pl from clang 23.1.6; never edited (1.6.214)
ccl_arm_deps('aes', ['aes', 'crypto', 'ssve-aes', 'sve-aes', 'sve2-aes']).
ccl_arm_deps('bf16', ['bf16', 'sme', 'sme-b16b16', 'sme-f16f16', 'sme-f64f64', 'sme-f8f16', 'sme-f8f32', 'sme-fa64', 'sme-i16i64', 'sme-lutv2', 'sme-mop4', 'sme-tmop', 'sme2', 'sme2p1', 'sme2p2', 'sme2p3', 'ssve-aes', 'ssve-bitperm', 'ssve-fexpa', 'ssve-fp8dot2', 'ssve-fp8dot4', 'ssve-fp8fma']).
ccl_arm_deps('brbe', ['brbe']).
ccl_arm_deps('bti', ['bti']).
ccl_arm_deps('btie', ['btie']).
ccl_arm_deps('cmpbr', ['cmpbr']).
ccl_arm_deps('cpa', ['cpa']).
ccl_arm_deps('crc', ['crc']).
ccl_arm_deps('crypto', ['crypto', 'aes', 'sha2', 'sha3', 'sm4', 'ssve-aes', 'sve-aes', 'sve-sha3', 'sve-sm4', 'sve2-aes', 'sve2-sha3', 'sve2-sm4']).
ccl_arm_deps('cssc', ['cssc']).
ccl_arm_deps('d128', ['d128']).
ccl_arm_deps('dit', ['dit']).
ccl_arm_deps('dotprod', ['dotprod']).
ccl_arm_deps('f16f32dot', ['f16f32dot']).
ccl_arm_deps('f16f32mm', ['f16f32mm']).
ccl_arm_deps('f16mm', ['f16mm']).
ccl_arm_deps('f32mm', ['f32mm']).
ccl_arm_deps('f64mm', ['f64mm']).
ccl_arm_deps('f8f16mm', ['f8f16mm']).
ccl_arm_deps('f8f32mm', ['f8f32mm']).
ccl_arm_deps('faminmax', ['faminmax']).
ccl_arm_deps('fcma', ['fcma']).
ccl_arm_deps('flagm', ['flagm']).
ccl_arm_deps('fp', ['fp', 'aes', 'bf16', 'crypto', 'dotprod', 'f16f32dot', 'f16f32mm', 'f16mm', 'f32mm', 'f64mm', 'f8f16mm', 'f8f32mm', 'faminmax', 'fcma', 'fp16', 'fp16fml', 'fp8', 'fp8dot2', 'fp8dot4', 'fp8fma', 'fprcvt', 'i8mm', 'jscvt', 'lsfe', 'lut', 'rdm', 'sha2', 'sha3', 'sm4', 'sme', 'sme-b16b16', 'sme-f16f16', 'sme-f64f64', 'sme-f8f16', 'sme-f8f32', 'sme-fa64', 'sme-i16i64', 'sme-lutv2', 'sme-mop4', 'sme-tmop', 'sme2', 'sme2p1', 'sme2p2', 'sme2p3', 'ssve-aes', 'ssve-bitperm', 'ssve-fexpa', 'ssve-fp8dot2', 'ssve-fp8dot4', 'ssve-fp8fma', 'sve', 'sve-aes', 'sve-b16mm', 'sve-f16f32mm', 'sve-sha3', 'sve-sm4', 'sve2', 'sve2-aes', 'sve2-bitperm', 'sve2-sha3', 'sve2-sm4', 'sve2p1', 'sve2p2', 'sve2p3']).
ccl_arm_deps('fp16', ['fp16', 'f16f32dot', 'f16f32mm', 'f16mm', 'f32mm', 'f64mm', 'fp16fml', 'sme', 'sme-b16b16', 'sme-f16f16', 'sme-f64f64', 'sme-f8f16', 'sme-f8f32', 'sme-fa64', 'sme-i16i64', 'sme-lutv2', 'sme-mop4', 'sme-tmop', 'sme2', 'sme2p1', 'sme2p2', 'sme2p3', 'ssve-aes', 'ssve-bitperm', 'ssve-fexpa', 'ssve-fp8dot2', 'ssve-fp8dot4', 'ssve-fp8fma', 'sve', 'sve-b16mm', 'sve-f16f32mm', 'sve2', 'sve2-aes', 'sve2-bitperm', 'sve2-sha3', 'sve2-sm4', 'sve2p1', 'sve2p2', 'sve2p3']).
ccl_arm_deps('fp16fml', ['fp16fml']).
ccl_arm_deps('fp8', ['fp8', 'f8f16mm', 'f8f32mm', 'fp8dot2', 'fp8dot4', 'fp8fma', 'sme-f8f16', 'sme-f8f32', 'ssve-fp8dot2', 'ssve-fp8dot4', 'ssve-fp8fma']).
ccl_arm_deps('fp8dot2', ['fp8dot2']).
ccl_arm_deps('fp8dot4', ['fp8dot4']).
ccl_arm_deps('fp8fma', ['fp8fma']).
ccl_arm_deps('fprcvt', ['fprcvt']).
ccl_arm_deps('gcie', ['gcie']).
ccl_arm_deps('gcs', ['gcs']).
ccl_arm_deps('hbc', ['hbc']).
ccl_arm_deps('hinte', ['hinte']).
ccl_arm_deps('i8mm', ['i8mm']).
ccl_arm_deps('ite', ['ite']).
ccl_arm_deps('jscvt', ['jscvt']).
ccl_arm_deps('ls64', ['ls64']).
ccl_arm_deps('lscp', ['lscp']).
ccl_arm_deps('lse', ['lse', 'd128', 'lse128']).
ccl_arm_deps('lse128', ['lse128', 'd128']).
ccl_arm_deps('lsfe', ['lsfe']).
ccl_arm_deps('lsui', ['lsui']).
ccl_arm_deps('lut', ['lut']).
ccl_arm_deps('memtag', ['memtag', 'mops-go', 'mtetc']).
ccl_arm_deps('mops', ['mops', 'mops-go']).
ccl_arm_deps('mops-go', ['mops-go']).
ccl_arm_deps('mtetc', ['mtetc']).
ccl_arm_deps('occmo', ['occmo']).
ccl_arm_deps('pauth', ['pauth']).
ccl_arm_deps('pauth-lr', ['pauth-lr']).
ccl_arm_deps('pmuv3', ['pmuv3']).
ccl_arm_deps('poe2', ['poe2']).
ccl_arm_deps('pops', ['pops']).
ccl_arm_deps('predres', ['predres', 'predres2']).
ccl_arm_deps('predres2', ['predres2']).
ccl_arm_deps('profile', ['profile']).
ccl_arm_deps('ras', ['ras', 'rasv2']).
ccl_arm_deps('rasv2', ['rasv2']).
ccl_arm_deps('rcpc', ['rcpc', 'rcpc3']).
ccl_arm_deps('rcpc3', ['rcpc3']).
ccl_arm_deps('rdm', ['rdm']).
ccl_arm_deps('rng', ['rng']).
ccl_arm_deps('sb', ['sb']).
ccl_arm_deps('sha2', ['sha2', 'crypto', 'sha3', 'sve-sha3', 'sve2-sha3']).
ccl_arm_deps('sha3', ['sha3', 'sve-sha3', 'sve2-sha3']).
ccl_arm_deps('simd', ['simd', 'aes', 'bf16', 'crypto', 'dotprod', 'f16f32dot', 'f16f32mm', 'f16mm', 'f8f16mm', 'f8f32mm', 'faminmax', 'fcma', 'fp16fml', 'fp8', 'fp8dot2', 'fp8dot4', 'fp8fma', 'i8mm', 'lut', 'rdm', 'sha2', 'sha3', 'sm4', 'sme', 'sme-b16b16', 'sme-f16f16', 'sme-f64f64', 'sme-f8f16', 'sme-f8f32', 'sme-fa64', 'sme-i16i64', 'sme-lutv2', 'sme-mop4', 'sme-tmop', 'sme2', 'sme2p1', 'sme2p2', 'sme2p3', 'ssve-aes', 'ssve-bitperm', 'ssve-fexpa', 'ssve-fp8dot2', 'ssve-fp8dot4', 'ssve-fp8fma', 'sve-aes', 'sve-sha3', 'sve-sm4', 'sve2-aes', 'sve2-sha3', 'sve2-sm4']).
ccl_arm_deps('sm4', ['sm4', 'sve-sm4', 'sve2-sm4']).
ccl_arm_deps('sme', ['sme', 'sme-b16b16', 'sme-f16f16', 'sme-f64f64', 'sme-f8f16', 'sme-f8f32', 'sme-fa64', 'sme-i16i64', 'sme-lutv2', 'sme-mop4', 'sme-tmop', 'sme2', 'sme2p1', 'sme2p2', 'sme2p3', 'ssve-aes', 'ssve-bitperm', 'ssve-fexpa', 'ssve-fp8dot2', 'ssve-fp8dot4', 'ssve-fp8fma']).
ccl_arm_deps('sme-b16b16', ['sme-b16b16']).
ccl_arm_deps('sme-f16f16', ['sme-f16f16']).
ccl_arm_deps('sme-f64f64', ['sme-f64f64']).
ccl_arm_deps('sme-f8f16', ['sme-f8f16']).
ccl_arm_deps('sme-f8f32', ['sme-f8f32']).
ccl_arm_deps('sme-fa64', ['sme-fa64']).
ccl_arm_deps('sme-i16i64', ['sme-i16i64']).
ccl_arm_deps('sme-lutv2', ['sme-lutv2']).
ccl_arm_deps('sme-mop4', ['sme-mop4']).
ccl_arm_deps('sme-tmop', ['sme-tmop']).
ccl_arm_deps('sme2', ['sme2', 'sme-b16b16', 'sme-f16f16', 'sme-f8f16', 'sme-f8f32', 'sme-lutv2', 'sme-mop4', 'sme-tmop', 'sme2p1', 'sme2p2', 'sme2p3', 'ssve-aes', 'ssve-bitperm', 'ssve-fexpa', 'ssve-fp8dot2', 'ssve-fp8dot4', 'ssve-fp8fma']).
ccl_arm_deps('sme2p1', ['sme2p1', 'sme2p2', 'sme2p3']).
ccl_arm_deps('sme2p2', ['sme2p2', 'sme2p3']).
ccl_arm_deps('sme2p3', ['sme2p3']).
ccl_arm_deps('ssbs', ['ssbs']).
ccl_arm_deps('ssve-aes', ['ssve-aes']).
ccl_arm_deps('ssve-bitperm', ['ssve-bitperm']).
ccl_arm_deps('ssve-fexpa', ['ssve-fexpa']).
ccl_arm_deps('ssve-fp8dot2', ['ssve-fp8dot2']).
ccl_arm_deps('ssve-fp8dot4', ['ssve-fp8dot4']).
ccl_arm_deps('ssve-fp8fma', ['ssve-fp8fma']).
ccl_arm_deps('sve', ['sve', 'f32mm', 'f64mm', 'sme-fa64', 'sve-b16mm', 'sve-f16f32mm', 'sve2', 'sve2-aes', 'sve2-bitperm', 'sve2-sha3', 'sve2-sm4', 'sve2p1', 'sve2p2', 'sve2p3']).
ccl_arm_deps('sve-aes', ['sve-aes', 'ssve-aes', 'sve2-aes']).
ccl_arm_deps('sve-aes2', ['sve-aes2']).
ccl_arm_deps('sve-b16b16', ['sve-b16b16', 'sme-b16b16']).
ccl_arm_deps('sve-b16mm', ['sve-b16mm']).
ccl_arm_deps('sve-bfscale', ['sve-bfscale']).
ccl_arm_deps('sve-bitperm', ['sve-bitperm', 'ssve-bitperm', 'sve2-bitperm']).
ccl_arm_deps('sve-f16f32mm', ['sve-f16f32mm']).
ccl_arm_deps('sve-sha3', ['sve-sha3', 'sve2-sha3']).
ccl_arm_deps('sve-sm4', ['sve-sm4', 'sve2-sm4']).
ccl_arm_deps('sve2', ['sve2', 'sme-fa64', 'sve2-aes', 'sve2-bitperm', 'sve2-sha3', 'sve2-sm4', 'sve2p1', 'sve2p2', 'sve2p3']).
ccl_arm_deps('sve2-aes', ['sve2-aes', 'ssve-aes', 'sve-aes']).
ccl_arm_deps('sve2-bitperm', ['sve2-bitperm', 'sme-fa64', 'ssve-bitperm', 'sve-bitperm', 'sve2', 'sve2-aes', 'sve2-sha3', 'sve2-sm4', 'sve2p1', 'sve2p2', 'sve2p3']).
ccl_arm_deps('sve2-sha3', ['sve2-sha3', 'sve-sha3']).
ccl_arm_deps('sve2-sm4', ['sve2-sm4', 'sve-sm4']).
ccl_arm_deps('sve2p1', ['sve2p1', 'sve2p2', 'sve2p3']).
ccl_arm_deps('sve2p2', ['sve2p2', 'sve2p3']).
ccl_arm_deps('sve2p3', ['sve2p3']).
ccl_arm_deps('tev', ['tev']).
ccl_arm_deps('the', ['the']).
ccl_arm_deps('tlbid', ['tlbid']).
ccl_arm_deps('tlbiw', ['tlbiw']).
ccl_arm_deps('wfxt', ['wfxt']).
