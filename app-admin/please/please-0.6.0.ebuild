# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	aho-corasick@1.1.5
	android_system_properties@0.1.6
	autocfg@1.5.1
	bindgen@0.69.5
	bitflags@2.13.2
	bumpalo@3.20.3
	cc@1.5.1
	cexpr@0.6.0
	cfg-if@1.0.5
	cfg_aliases@0.2.2
	chrono@0.4.45
	clang-sys@1.9.1
	core-foundation-sys@0.8.7
	deranged@0.5.8
	either@1.18.0
	find-msvc-tools@0.1.14
	futures-core@0.3.34
	futures-task@0.3.34
	futures-util@0.3.34
	getopts@0.2.24
	getrandom@0.2.17
	glob@0.3.4
	hostname@0.4.2
	iana-time-zone-haiku@0.1.2
	iana-time-zone@0.1.65
	itertools@0.12.1
	js-sys@0.3.106
	lazy_static@1.5.0
	lazycell@1.3.0
	libc@0.2.189
	log@0.4.34
	memchr@2.8.3
	minimal-lexical@0.2.1
	nix@0.31.3
	nom@7.1.3
	num-conv@0.2.2
	num-traits@0.2.19
	num_threads@0.1.7
	once_cell@1.21.4
	pam-rs-macros@0.0.4
	pam-rs@0.9.5
	pam-sys@1.0.0-alpha5
	pin-project-lite@0.2.17
	powerfmt@0.2.0
	ppv-lite86@0.2.21
	proc-macro2@1.0.107
	quote@1.0.47
	rand@0.8.8
	rand_chacha@0.3.1
	rand_core@0.6.4
	regex-automata@0.4.18
	regex-syntax@0.8.11
	regex@1.13.1
	rpassword@7.5.4
	rtoolbox@0.0.6
	rustc-hash@1.1.0
	rustversion@1.0.23
	serde_core@1.0.229
	serde_derive@1.0.229
	shlex@1.3.0
	shlex@2.0.1
	slab@0.4.12
	syn@1.0.109
	syn@2.0.119
	syn@3.0.6
	syslog@7.0.0
	time-core@0.1.9
	time-macros@0.2.32
	time@0.3.55
	unicode-ident@1.0.26
	unicode-width@0.2.2
	uzers@0.11.3
	wasi@0.11.1+wasi-snapshot-preview1
	wasm-bindgen-macro-support@0.2.129
	wasm-bindgen-macro@0.2.129
	wasm-bindgen-shared@0.2.129
	wasm-bindgen@0.2.129
	windows-core@0.62.2
	windows-implement@0.60.2
	windows-interface@0.59.3
	windows-link@0.2.1
	windows-result@0.4.1
	windows-strings@0.5.1
	windows-sys@0.61.2
	zerocopy-derive@0.8.59
	zerocopy@0.8.59
"

inherit bash-completion-r1 cargo pam

DESCRIPTION="please, a polite regex-first sudo alternative"
HOMEPAGE="https://gitlab.com/edneville/please"
SRC_URI="
	https://gitlab.com/edneville/please/-/archive/v${PV}/please-v${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+=" Apache-2.0 BSD MIT Unicode-3.0"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="sys-libs/pam"
RDEPEND="${DEPEND}"

S="${WORKDIR}/please-v${PV}"

src_test() {
	# test_expand* fails; needs nightly rust
	cargo_src_test -- --skip test_expand
}

src_install() {
	cargo_src_install

	fperms 4755 /usr/bin/please /usr/bin/pleaseedit

	dodoc README.md examples/please.ini
	doman man/please.1 man/please.ini.5

	insinto /etc
	insopts -m0600
	doins examples/please.ini

	diropts -m0700
	keepdir /etc/please.d

	newbashcomp completions/bash/please please
	bashcomp_alias please pleaseedit

	insinto /usr/share/zsh/site-function
	doins completions/zsh/_please
	fowners root:root /usr/share/zsh/site-functions/_please
	fperms 0644 /usr/share/zsh/site-functions/_please

	pamd_mimic_system please auth account session
	pamd_mimic_system pleaseedit auth account session
}
