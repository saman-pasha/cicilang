int st() { int a = 1; auto l = [&]() { int a = 2; return a; }; return l() + a; }
