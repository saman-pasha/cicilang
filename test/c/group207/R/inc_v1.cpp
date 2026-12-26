class Char;
template <class T> class Vec {
 public:
  void *p;
  Vec();
  virtual ~Vec();
  virtual T GET(unsigned long) const;
};
class Req { public: Vec<Char> CONTENT(); int k; };
int w(Req &s) { return s.k; }
