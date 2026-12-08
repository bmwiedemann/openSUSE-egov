# openSUSE-egov

Files for the national e-government variants of openSUSE Slowroll:
desktop launchers for government web services, eID card and signing
setup, default settings and a Windows-like KDE Plasma desktop.

The RPM packaging (spec files, changelogs, README.SUSE) lives in the
Open Build Service; these packages fetch the files from here with an
`obs_scm` service, pinned to a commit.

| Directory | OBS project | Package |
|-----------|-------------|---------|
| `common/slowroll-plasma-desktop` | `home:bmwiedemannai:Slowroll:common` | slowroll-plasma-desktop |
| `svn/euprava-desktop` | `home:bmwiedemannai:Slowroll-SVN` | euprava-desktop |
| `svn/proxsign-launcher` | `home:bmwiedemannai:Slowroll-SVN` | proxsign-launcher |
| `svn/slovenian-eid` | `home:bmwiedemannai:Slowroll-SVN` | slovenian-eid |
| `svn/slowroll-svn-defaults` | `home:bmwiedemannai:Slowroll-SVN` | slowroll-svn-defaults |
| `deu/egov-de-desktop` | `home:bmwiedemannai:Slowroll-DEU` | egov-de-desktop |
| `deu/german-eid` | `home:bmwiedemannai:Slowroll-DEU` | german-eid |
| `deu/slowroll-deu-defaults` | `home:bmwiedemannai:Slowroll-DEU` | slowroll-deu-defaults |
| `deu/xrechnung-validate` | `home:bmwiedemannai:Slowroll-DEU` | xrechnung-validator-configuration |

`common/` is shared by all variants; `svn/` is Slovenia, `deu/` Germany
(the ISO 3166 alpha-3 codes also used in the OBS project names).

The CA certificates in `svn/slovenian-eid` are the public certificates
published by the Slovenian trust service providers (SI-TRUST, SIGEN-CA,
SIGOV-CA), included unchanged.

## License

MIT, see [LICENSE](LICENSE), except for the CA certificates above.
