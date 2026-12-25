// a member's initializer that does not fit its array or its scalar: its own line, and nothing past the array
struct R { int a[2] = {1, 2, 3}; };
struct R2 { char s[3] = "abc"; };
struct R3 { int a[2] = 1; };
struct R5 { int a[2] = {1.5, 2}; };
struct P { int x, y; }; struct R6 { P p = {1, 2, 3}; };
struct R7 { P p[2] = {{1, 2}, {3, 4}, {5, 6}}; };
struct R8 { int a[2][2] = {{1, 2, 3}, {4}}; };
struct R9 { int i = {1, 2}; };
struct Rb { int a[2]; Rb() : a{1, 2, 3} {} };
struct Rc { P p{1, 2, 3}; };
