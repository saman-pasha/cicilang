template <class... T> int t3(T... t) { return (t + ...); } int t4() { return t3(); }
