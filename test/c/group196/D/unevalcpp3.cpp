int gi; double gd;
template <class T> int ta(T t) { return sizeof(gi = t); }
template <class T> int tb(T t) { return sizeof(gi++, t); }
template <class T> int tc(T t) { return sizeof(gi += sizeof(T)); }
template <class T> int td(T t) { return noexcept(gi = t); }
int main() { return 0; }
