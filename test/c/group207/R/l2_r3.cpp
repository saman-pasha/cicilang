#include <format>
#include <stdexcept>
#include <system_error>
#include <optional>
#include <variant>
#include <any>
#include <functional>
#include <cstdio>
#include <typeinfo>
#include <new>
#include <future>
int main() { try { throw std::format_error("x"); } catch (const std::format_error &e) { printf("%s ", e.what()); } try { std::vformat("{}", std::make_format_args()); } catch (const std::format_error &) { printf("fe "); } try { std::vformat("{}", std::make_format_args()); } catch (const std::runtime_error &) { printf("re "); }
  try { std::optional<int> o; (void)o.value(); } catch (const std::bad_optional_access &) { printf("oa "); } try { std::variant<int, char> v; (void)std::get<1>(v); } catch (const std::bad_variant_access &) { printf("va "); } try { std::any a; (void)std::any_cast<int>(a); } catch (const std::bad_any_cast &) { printf("ac "); } try { std::function<void()> f; f(); } catch (const std::bad_function_call &) { printf("fc "); }
  try { throw std::system_error(std::make_error_code(std::errc::io_error)); } catch (const std::system_error &) { printf("se "); } try { std::promise<int> p; (void)p.get_future(); (void)p.get_future(); } catch (const std::future_error &) { printf("ft "); } try { throw std::out_of_range("r"); } catch (const std::logic_error &) { printf("le "); } printf("%d\n", typeid(std::format_error) == typeid(std::runtime_error)); return 0; }
