enum E { a, b, c }; int f(enum E e) { switch (e) { case a: return q; default: return 1; } switch (q) { case a: return 2; } return 0; }
