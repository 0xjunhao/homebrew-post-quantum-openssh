class PostQuantumOpenssh < Formula
  desc "OpenSSH with Fedora 46 post-quantum patches (MLKEM, MLDSA-44/65/87)"
  homepage "https://src.fedoraproject.org/rpms/openssh"
  url "https://cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-10.6p2.tar.gz"
  mirror "https://cloudflare.cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-10.6p2.tar.gz"
  version "10.6p2"
  sha256 "9ae44872090cf2f06b3cf9ff147e7f16f309671340763ed2f99248398ae29d5b"
  license "SSH-OpenSSH"

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build
  depends_on "krb5"
  depends_on "ldns"
  depends_on "libfido2"
  depends_on :macos
  depends_on "openssl@4"

  conflicts_with "openssh", because: "both install the OpenSSH binaries"

  resource "fedora" do
    url "https://src.fedoraproject.org/rpms/openssh.git",
        revision: "f958b13e6aae33a73e98888cc8c03459905972ff"
  end

  def install
    (buildpath/"fedora").install resource("fedora")
    (buildpath/"fedora").glob("0*.patch").sort.each { |p| system "patch", "-p1", "-i", p }
    (buildpath/"shim/openssl/fips.h").write <<~C
      #include <openssl/evp.h>
      #define FIPS_mode() EVP_default_properties_is_fips_enabled(NULL)
    C
    ENV.append "CPPFLAGS", "-I#{buildpath}/shim"
    system "autoreconf", "-fi"
    args = %W[
      --sysconfdir=#{etc}/ssh
      --with-ldns
      --with-libedit
      --with-kerberos5=#{formula_opt_prefix("krb5")}
      --with-pam
      --with-ssl-dir=#{formula_opt_prefix("openssl@4")}
      --with-security-key-builtin
    ]
    system "./configure", *args, *std_configure_args
    system "make"
    ENV.deparallelize
    system "make", "install-nokeys"

    # Don't hardcode Cellar paths in configuration files
    inreplace etc/"ssh/sshd_config", prefix, opt_prefix, audit_result: false
  end

  post_install_steps do
    run "ssh-keygen", args: ["-A"], base: :bin
  end

  def caveats
    <<~EOS
      To use post-quantum-openssh by default, add this to ~/.zshrc:
        export PATH="#{opt_bin}:$PATH"
    EOS
  end

  test do
    assert_match "OpenSSH_10.6", shell_output("#{bin}/ssh -V 2>&1")
    assert_match "ssh-mldsa-65", shell_output("#{bin}/ssh -Q key")
  end
end
