int a = '\u0041', b = '\u00e9', c = '\u0024';
const char *s = "\u0041\u00e9\u0001\U0000d800\U00110000";
int d = '\ud800', e = '\u12', f = '\x', g = '\8', h = '\400';
const char *t = "\u{}\x\x{}\o{9}\N";
int i = u'\U0001F600';
