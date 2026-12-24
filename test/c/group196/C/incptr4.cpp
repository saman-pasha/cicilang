struct I; struct J { int a; }; struct K : J { };
J *a(I *i) { return static_cast<J *>(i); }
I *b(J *j) { return static_cast<I *>(j); }
K *c(J *j) { return static_cast<K *>(j); }
