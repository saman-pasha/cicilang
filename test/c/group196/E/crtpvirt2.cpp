struct Shape { double k = 1; virtual double area() const = 0; virtual ~Shape() {} };
template <class T> struct Cl : Shape { double area() const override { return static_cast<const T *>(this)->impl(); } }; struct Tri : Cl<Tri> { double impl() const { return 0.5; } };
int main() { Tri c; Shape &s = c; return s.area() * 10; }
