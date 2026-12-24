constexpr const char *nul = nullptr; constexpr char tag[] = "GET"; constexpr char hi[] = "\xff"; constexpr int *z = 0;
static_assert(nul == nullptr);
static_assert(!nul);
static_assert(z == 0);
static_assert(hi[0] == '\xff');
static_assert(tag + 3 == &tag[3]);
static_assert(*(tag + 3) == '\0');
static_assert(tag == &tag[0]);
static_assert(nul != tag);
constexpr const char *t2 = tag; static_assert(t2 == tag); static_assert(t2 + 1 > t2); static_assert(&tag[2] - t2 == 2);
int main() { return 0; }
