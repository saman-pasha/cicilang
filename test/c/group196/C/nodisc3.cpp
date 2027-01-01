struct S { int a; S(int); }; struct R { int a; }; void f() { S(1); S{2}; R{3}; R(); S(1).a; }
