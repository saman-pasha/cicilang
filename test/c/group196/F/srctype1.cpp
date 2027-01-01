template <class T> struct V {
    using value_type = T;
    typedef T *pointer;
    typedef const value_type *const_pointer;
    value_type *data();
    pointer get() const;
    const_pointer cget() const;
    const value_type *cd() const;
    static pointer make();
    T *raw();
    value_type one();
};
int main() {
    int a[4]; int *p = a + 2; V<long> v;
    auto d = p - v.data();
    bool b = p == v.get();
    bool c = v.cget() == p;
    bool e = p < v.cd();
    bool f = p == V<long>::make();
    bool g = p == v.raw();
    bool i = p == v.one();
    const char *s = v.data();
    s = v.get();
}
