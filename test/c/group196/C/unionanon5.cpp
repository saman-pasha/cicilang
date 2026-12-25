struct V { int z; union { int i; struct { short a, b; }; }; }; struct D : V { int k() const { return z; } };
int main() { V v; v.z = 1; v.i = 0x20003; int V::*pm = &V::i; short V::*pb = &V::b; short D::*pd = &D::b; D d; d.b = 9; return v.*pm - 0x20003 + v.*pb * 10 + d.*pd - 29; }
