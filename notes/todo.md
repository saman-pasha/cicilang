# What the main session does itself before the gates
- (done in 1.6.202) the native lexer ends on `1.5e;`; the work-around stays, it keeps the places of the tokens after such a number
- docs at the end: test/toolchain.pins (cocolog f395e93 4.0.3, ZiguratIP 9b5263c), README (gates list), RULES gates topic
- G27: clang's resource directory searched last: tell the owner
- FIRST WHEN THE WORK GOES ON: test/c/run/stringizevo.c does not build (on main since 1.6.203 at the latest, area B's chained comparison): `#define SO2(a, ...) #__VA_OPT__(<a>__VA_ARGS__ x)`
  is stringized, and the driver's own expansion (dr_xtok_file, asked by dr_chain_words/2) leaves its `<` and `>` as operators: a valid program refused. `#__VA_OPT__(...)` must be one string token there
