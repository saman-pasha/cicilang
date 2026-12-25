// THE VARIANT MEMBER THAT DELETES A UNION'S DEFAULT CONSTRUCTOR, TWO CLASSES DEEP (1.6.219)
struct M { M() {} int v; };
struct H { union N { M m; int i; } n; };
struct H2 { union { M m; int i; }; };
struct H3 { H h; int k; };
struct H4 : H {}; struct H5 { union Q { M m; int i; Q() {} } q; };
union V { M m; int j; };
struct D { ~D() {} }; struct H6 { union W { D d; int i; } w; };
int main() { H h; H2 h2; H3 h3; H4 h4; H5 h5; V v; H6 h6; H *p = new H; return 0; }
