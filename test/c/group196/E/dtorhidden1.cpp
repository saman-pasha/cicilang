struct PD { private: ~PD(); }; struct FD { friend struct H2; private: ~FD() {} }; struct H1 { PD d; H1(); }; struct H2 { FD d; };
struct Base { protected: ~Base() {} int k; }; struct Der : Base { int m; };
int main() { H2 h; Der d; d.m = 1; return d.m - 1; }
