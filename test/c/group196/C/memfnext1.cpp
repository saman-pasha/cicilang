struct C { int m(); virtual int v(); };
int (C::*pm)() = &C::m;
int (C::*pv)() = &C::v;
int k(C &c) { return (c.*pm)(); }
