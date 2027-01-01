#include <vector>
struct Os { Os &operator<<(int); };
class Char;
template <class T> class Vec {
 public:
  void *p;
  Vec();
  Vec(const Vec<T> &);
  virtual ~Vec();
  virtual T GET(unsigned long) const;
  virtual const std::vector<T> &value() const;
  T &operator[](size_t);
  friend Os &operator<<(Os &o, const Vec<T> &v) {
    if (v.p) { const std::vector<T> &e = *(std::vector<T> *)v.p; for (size_t i = 0; i < e.size(); i++) o << e[i]; }
    return o;
  }
};
class Req { public: Vec<Char> CONTENT(); int k; };
Os &w(Os &o, Req &s) { return o << s.k; }
