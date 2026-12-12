// A MEMBER FUNCTION'S TIED RESULT IS A BORROW OF ITS OBJECT'S OWN FIELD (1.6.129): a call that may replace the field ends it
#include <cstdlib>
struct V {
    own int *data; int len;
    int *begin() tie this { return data; }
    void grow() { free(data); data = (int *)malloc(16); len = 4; }
    ~V() { free(data); }
};
int main() { V v{(int *)malloc(8), 2}; if (!v.data) return 1; int *p = v.begin(); v.grow(); return p[0]; }
