#include <stdio.h>
#include <stdlib.h>
#include <string.pl>
#include <tuple.pl>
#include <variant.pl>
int main(void) { tuple_element<0, tuple<int, string> > a = 1; tuple_element<0, tuple<int, double> > b = 2; tuple_element<1, tuple<int, string> > s = "abc"; variant_alternative<1, variant<int, string> > t = s + "d"; printf("%d %s\n", a + b, c_str(t)); return 0; }
