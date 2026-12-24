struct V { virtual int f(); virtual ~V(); }; struct W : V { int f(); virtual int g(); ~W(); };
class X { public: virtual int f(); }; class Y : public X { int f(); ~Y(); }; struct Z final { virtual void f(); };
class PD { ~PD(); public: virtual int f(); }; class PP { protected: ~PP(); public: virtual int f(); }; class NN : public V { int q; };
namespace n { struct In { struct Deep { virtual void f(); }; virtual void g(); }; } struct Two : X { int f(); }; struct Three : Two { int f() override; };
struct Four { int plain; ~Four(); }; struct Five : Two { int f() const; };
