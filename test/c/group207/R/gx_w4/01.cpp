int h(); struct Q { static constexpr int k = h(); static const int j = h(); }; int g() { return Q::k; }
