typedef int I;
struct S { void a(I); void a(int); };
struct S2 { void a(I) { } void a(int) { } };
struct S3 { int a(I); void a(int); };
struct S4 { void a(I) const; void a(int); };
struct S5 { typedef int J; void a(J); void a(int); };
struct S6 { static void a(I); void a(int); };
int main() { }
