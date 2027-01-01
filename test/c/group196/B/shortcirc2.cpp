enum { E2 = 1 || 1 / 0 };
enum { E3 = 0 && 1 / 0 };
enum { E4 = 1 ? 2 : 1 / 0 };
struct S { int c : 1 || 1 / 0; };
static_assert(1 || 1 / 0, "");
int a5[1 || 1 / 0];
int main() { return E2 + E3 + E4 + (int)sizeof a5 - 6; }
