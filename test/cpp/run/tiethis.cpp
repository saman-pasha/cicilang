// A MEMBER FUNCTION'S RESULT TIED TO ITS OBJECT (1.6.129): `tie this' after the function's qualifiers, in its class and where
// it is defined out of it. The result is a borrow of the object's own field, as a free function's tied result is of
// its parameter's: a call that may replace the field ends it, and it leaves no function that the object does not
// outlive. With no tie the caller held new memory, `plain pointer not consumed'
#include <cstdio>
#include <cstdlib>
struct V {
    own int *data; int len;
    int *begin() tie this { return data; }
    const int *cbegin() const tie this { return data; }
    int *at(int i) tie this;
    int size() const { return len; }
    ~V() { free(data); }
};
int *V::at(int i) tie this { return data + i; }
static int sum(const V &v) { int s = 0; const int *p = v.cbegin(); for (int i = 0; i < v.size(); i++) s += p[i]; return s; }
int main() {
    V v{(int *)malloc(3 * sizeof(int)), 3};
    if (!v.data) return 1;
    int *b = v.begin();
    b[0] = 4; b[1] = 5; b[2] = 6;
    int *q = v.at(1);
    *q += 10;
    const int *p = v.cbegin();
    std::printf("%d %d %d %d\n", p[0], p[1], p[2], sum(v));
    return 0;
}
