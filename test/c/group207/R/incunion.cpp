struct I;
union U { int a; I i; };
union { int a; I i; } v;
struct K { union { int a; I i; }; union Z { I j; } z; };
int main() { union { I i; } q; union Q { I i; }; typedef union { I k; } T; return 0; }
