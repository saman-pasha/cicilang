struct A { int a; }; struct B { int b; }; struct D : A, B { int d; }; struct V : virtual B { int v; }; struct F { int f; }; typedef D Dt;
V *a1(B *b) { return reinterpret_cast<V *>(b); } B *a2(V *b) { return reinterpret_cast<B *>(b); } A *a3(D *b) { return reinterpret_cast<A *>(b); } D *a4(A *b) { return reinterpret_cast<D *>(b); } F *a5(D *b) { return reinterpret_cast<F *>(b); }
B &a6(Dt &b) { return reinterpret_cast<B &>(b); } const B *a7(const Dt *b) { return reinterpret_cast<const B *>(b); } int a8(D &d) { return reinterpret_cast<B *>(&d)->b + reinterpret_cast<B &>(d).b; }
