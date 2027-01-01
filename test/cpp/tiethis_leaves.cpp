// A MEMBER FUNCTION'S TIED RESULT LEAVES NO FUNCTION THAT ITS OBJECT DOES NOT OUTLIVE (1.6.129): v ends with leak()
#include <cstdlib>
struct V {
    own int *data; int len;
    int *begin() tie this { return data; }
    ~V() { free(data); }
};
int *leak() { V v{(int *)malloc(8), 2}; return v.begin(); }
int main() { int *p = leak(); return p ? 0 : 1; }
