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
# %setup -q ki jagah manually extract karo
# Taaki tarball structure se koi problem na ho
cd %{_builddir}
rm -rf %{name}-%{version}
mkdir -p %{name}-%{version}
tar -xzf %{SOURCE0} -C %{name}-%{version} --strip-components=1 || \
tar -xzf %{SOURCE0} -C %{name}-%{version}
cd %{name}-%{version}

%build
echo "Build step chal raha hai..."

%install
mkdir -p %{buildroot}/usr/local/bin
mkdir -p %{buildroot}/etc/myapp
mkdir -p %{buildroot}/var/log/myapp

# Main script install karo
install -m 755 %{_builddir}/%{name}-%{version}/scripts/myapp.sh \
               %{buildroot}/usr/local/bin/myapp

# Config file install karo
install -m 644 %{_builddir}/%{name}-%{version}/config/myapp.conf \
               %{buildroot}/etc/myapp/myapp.conf

%files
/usr/local/bin/myapp
/etc/myapp/myapp.conf
%dir /var/log/myapp

%changelog
* Sun Aug 09 2026 Your Name <your@email.com> - 1.0-1
- Initial release
- GitHub Actions se build hoti hai
- GHCR mein Docker image mein pack hoti hai
