struct A { int a; union { int a; int c; }; }; struct A2 { int b; struct { int b; }; int c; }; union U3 { int d; union { float d; }; };
