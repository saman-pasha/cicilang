int a = _Generic(U"a", unsigned int *: 1, default: 2);
int b = _Generic(u"a", unsigned short *: 1, default: 2);
int c = _Generic(U'a', unsigned int: 1, default: 2);
int d = _Generic(u'a', unsigned short: 1, default: 2);
_Static_assert(_Generic(U"a", unsigned int *: 1, default: 2) == 1, "a");
_Static_assert(_Generic(u"a", unsigned short *: 1, default: 2) == 1, "b");
_Static_assert(_Generic(U'a', unsigned int: 1, default: 2) == 1, "c");
_Static_assert(_Generic(u'a', unsigned short: 1, default: 2) == 1, "d");
short *s = u"ab";
int main(void) { return a * 1000 + b * 100 + c * 10 + d - 1111; }
