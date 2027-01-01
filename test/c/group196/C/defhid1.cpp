struct C { private: C(); }; struct D { C c; }; struct E : C { }; struct P { protected: P(); }; struct Q : P { }; struct R { P p; }; struct Fr { private: Fr(); friend struct Us; }; struct Us { Fr f; };
int main() { Q q; Us u; }
