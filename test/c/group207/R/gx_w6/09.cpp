#include <string_view>
template <class T> struct Name { static constexpr std::string_view value = "other"; }; template <> struct Name<int> { static constexpr std::string_view value = "int"; }; template <> struct Name<char> { static constexpr std::string_view value{"char"}; };
template <class T> constexpr std::string_view name_v = Name<T>::value; static_assert(Name<int>::value == "int" && Name<char>::value.size() == 4 && Name<long>::value.front() == 'o'); static_assert(name_v<int> == "int"); int main() { return 0; }
