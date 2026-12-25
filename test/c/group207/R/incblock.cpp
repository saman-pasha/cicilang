struct I;
int f() { union { I i; } q; return 0; }
int g() { union Q { I i; }; return 0; }
int h() { typedef union { I k; } T; return 0; }
int k() { struct Q { I i; } q; return 0; }
int l() { struct { I i; } q; return 0; }
int main() { return 0; }
