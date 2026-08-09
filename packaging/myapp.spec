Name:           myapp
Version:        1.0
Release:        1%{?dist}
Summary:        My Sample Application

License:        MIT
URL:            https://github.com/%{name}
Source0:        %{name}-%{version}.tar.gz

BuildArch:      noarch

%description
Ye ek sample application hai jo RPM pipeline test karne ke liye bani hai.
GitHub Actions se build hoti hai aur GHCR mein store hoti hai.

%prep
# Sources directly BUILD dir mein hain - koi extract nahi chahiye

%build
echo "Build step..."

%install
mkdir -p %{buildroot}/usr/local/bin
mkdir -p %{buildroot}/etc/myapp
mkdir -p %{buildroot}/var/log/myapp

install -m 755 %{_builddir}/%{name}-%{version}/scripts/myapp.sh  %{buildroot}/usr/local/bin/myapp
install -m 644 %{_builddir}/%{name}-%{version}/config/myapp.conf %{buildroot}/etc/myapp/myapp.conf

%files
/usr/local/bin/myapp
/etc/myapp/myapp.conf
%dir /var/log/myapp

%changelog
* Sun Aug 09 2026 Your Name <your@email.com> - 1.0-1
- Initial release
