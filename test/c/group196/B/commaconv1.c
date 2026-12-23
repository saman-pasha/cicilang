/* the conversion of a comma's value (1.6.196) */
int f(int k) { int i = (k, 1.5); signed char c = (k, 300); _Bool b = (k, 1.5); i = (k++, 2.5); float q = (k, 1); return i + c + b + q; }
int g(int, char);
int h(int k) { g((k, 2.5), (k, 300)); return (k, 3.5); }
int m(int k, double d) { k = (k, d); k = (d, (k, 4.5)); return (k++, 1.5) + 0; }
int f2(int k, double d) { int i = (k, -1.5); i = (k, d); i = (k, 1 ? 2.5 : 3); signed char c = (k, k ? 300 : 1); i = k ? (k, 1.5) : 2; c = ((k, 300)); float q = (k, 0.1); q = (k, 16777217); return i + c + q; }
