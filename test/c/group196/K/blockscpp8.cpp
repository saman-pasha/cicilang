template <class T> struct is_block { static const bool value = false; };
template <class _Rp, class... _Args> struct is_block<_Rp (^)(_Args...)> { static const bool value = true; };
namespace fn {
extern "C" void* _Block_copy(const void*);
extern "C" void _Block_release(const void*);
template <class F> class base;
template <class R, class... A> class base<R(A...)> { public: virtual R operator()(A...) = 0; virtual ~base() {} };
template <class F, class S> class func;
template <class F, class R, class... A> class func<F, R(A...)> : public base<R(A...)> { F f; public: explicit func(F g) : f(g) {} virtual R operator()(A... a) { return f(a...); } };
template <class R1, class... A1, class R, class... A>
class func<R1 (^)(A1...), R(A...)> : public base<R(A...)> {
  typedef R1 (^__block_type)(A1...);
  __block_type __f_;
public:
  explicit func(__block_type const& __f) : __f_(reinterpret_cast<__block_type>(__f ? _Block_copy(__f) : nullptr)) {}
  virtual ~func() { if (__f_) _Block_release(__f_); }
  virtual R operator()(A... a) { return __f_(a...); }
};
}
int twice(int x) { return 2 * x; }
int main() { fn::func<int (*)(int), int(int)> f(twice); return f(3) + is_block<int>::value - 6; }
