enum E { A }; int f() { enum E : long { B }; E e = 1; return e; }
