enum E { a, b, c }; int f(enum E e) { int r = 0; switch (e) { case a: r = q; break; } switch (e) { case a: case 7: r = 1; } switch (e) { case a: case b: r = q; case b: r = 2; } return r; }
