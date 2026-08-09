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
%setup -q

%build
# Agar koi compile step ho to yahan likho
# make %{?_smp_mflags}
echo "Build step chal raha hai..."

%install
# App files install karo
mkdir -p %{buildroot}/usr/local/bin
mkdir -p %{buildroot}/etc/myapp
mkdir -p %{buildroot}/var/log/myapp

# Main script install karo
install -m 755 scripts/myapp.sh %{buildroot}/usr/local/bin/myapp

# Config file install karo
install -m 644 config/myapp.conf %{buildroot}/etc/myapp/myapp.conf

%files
/usr/local/bin/myapp
/etc/myapp/myapp.conf
%dir /var/log/myapp

%changelog
* Sun Aug 09 2026 Your Name <your@email.com> - 1.0-1
- Initial release
- GitHub Actions se build hoti hai
- GHCR mein Docker image mein pack hoti hai
