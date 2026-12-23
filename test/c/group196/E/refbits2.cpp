// an anonymous struct's in an anonymous union
extern "C" int printf(const char *, ...);
static union { struct { unsigned bf : 3; }; unsigned w; };
int main() { bf = 5; const unsigned &q = bf; bf = 2; printf("%u %u\n", q, bf); }
