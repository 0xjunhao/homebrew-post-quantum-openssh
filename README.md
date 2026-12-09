# Enhanced Post-Quantum OpenSSH for macOS

Homebrew tap for OpenSSH with enhanced post-quantum security for both key exchange and authentication.
Based on OpenSSH 10.6p2 with post-quantum patches from Fedora 46.

Adds on top of upstream OpenSSH 10.6p2:

- Pure ML-DSA authentication: `ssh-mldsa-44`, `ssh-mldsa-65`, `ssh-mldsa-87`
- ML-KEM-1024 key exchange: `mlkem1024nistp384-sha384`

## Installation

This formula conflicts with Homebrew's `openssh`. Uninstall it first if installed.

```sh
brew tap 0xjunhao/post-quantum-openssh
brew install 0xjunhao/post-quantum-openssh/post-quantum-openssh
```

Add the installed binaries to your `PATH`:

```sh
echo 'export PATH="/opt/homebrew/opt/post-quantum-openssh/bin:$PATH"' >> ~/.zshrc
exec zsh
```

## Verification

Verify the installed version:

```sh
$ ssh -V
OpenSSH_10.6p2, OpenSSL 4.1.1 1 Dec 2026
```

Verify supported post-quantum algorithms:

```sh
$ ssh -Q key | grep mldsa
ssh-mldsa44-ed25519
ssh-mldsa44-ed25519-cert
ssh-mldsa-44
ssh-mldsa-44-cert-v01@golang.org
ssh-mldsa-65
ssh-mldsa-65-cert-v01@golang.org
ssh-mldsa-87
ssh-mldsa-87-cert-v01@golang.org
$ ssh -Q kex | grep mlkem
mlkem768x25519-sha256
mlkem768nistp256-sha256
mlkem1024nistp384-sha384
```

## Usage

Generate a post-quantum SSH authentication key:

```sh
# ML-DSA-65 (NIST security level 3)
ssh-keygen -t mldsa65

# ML-DSA-87 (NIST security level 5)
ssh-keygen -t mldsa87
```

Connect using ML-KEM-1024 key exchange:

```sh
# ML-KEM-1024 (NIST security level 5)
ssh -o KexAlgorithms=mlkem1024nistp384-sha384 user@host
```

Both the SSH client and server must support the corresponding post-quantum algorithms. Compatible builds include this formula and Fedora 46 OpenSSH.

## Update

```sh
brew update
brew upgrade 0xjunhao/post-quantum-openssh/post-quantum-openssh
```
