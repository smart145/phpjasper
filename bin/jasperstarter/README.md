
JasperStarter - Running JasperReports from command line
--------------------------------------------------------

JasperStarter is an opensource command line launcher and batch compiler for
[JasperReports][].

The project homepage is [github.com/smart145/jasperstarter][].

> **Smart 145 fork.** This is a maintained fork of
> [bitbucket.org/cenote/jasperstarter][], which has not been updated since
> January 2022. It needs **Java 17 or later** and uses JasperReports 6.21.5.
> See [CHANGES](https://github.com/smart145/jasperstarter/blob/main/CHANGES) for the differences.

**JasperStarter is not vulnerable to [CVE-2021-44228](https://nvd.nist.gov/vuln/detail/CVE-2021-44228).**

Releases of the original project up to 3.5.0 contain log4j-1.2.17, which is
affected by [CVE-2019-17571](https://nvd.nist.gov/vuln/detail/CVE-2019-17571).
This fork uses log4j 2.26.1.

It has the following features:

  * Run any JasperReport that needs a jdbc, csv, xml, json, jsonql or empty datasource
  * Use with any database for which a jdbc driver is available
  * Run reports with subreports
  * Execute reports that need runtime parameters. Any parameter whose class has
    a string constructor is accepted. Additionally the following types are
    supported or have special handlers:
    * date, image (see usage), locale
  * Optionally prompt for report parameters
  * Print directly to system default or given printer
  * Optionally show printer dialog to choose printer
  * Optionally show printpreview
  * Export to file in the following formats:
    * pdf, rtf, xls, xlsMeta, xlsx, docx, odt, ods, pptx, csv, csvMeta, html, xhtml, xml, jrprint
  * Export multiple formats in one commanding call
  * Compile, print and export in one commanding call
  * View, print or export previously filled reports (use jrprint file as input)
  * Can compile a whole directory of .jrxml files.
  * Integrate in non Java applications (for example PHP, Python)
  * Binary executable on Windows
  * Includes JasperReports so this is the only tool you need to install
  * "Diskless" operation using stdin and stdout for input data and output.

Requirements:

  * Java 17 or later
  * A JDBC 2.1 driver for your database


### Quickstart

  * Download JasperStarter from [GitHub Releases][Releases].
  * Extract the distribution archive to any directory on your system.
  * Add the _./bin_ directory of your installation to your searchpath (on
    Windows: invoke setup.exe).
  * Put your jdbc drivers in the _./jdbc_ directory of your installation or
    use _\--jdbc-dir_ to point to a different directory.

Invoke JasperStarter with _\-h_ to get an overview:

    $ jasperstarter -h

Invoke JasperStarter with _process \-h_ to get help on the process command:

    $ jasperstarter process -h

Example with reportparameters:

    $ jasperstarter pr report.jasper -t mysql -u myuser -f pdf -H myhost \
     -n mydb -o report -p secret -P CustomerNo=10 StartFrom=2012-10-01

Example with hsql using database type generic:

    $ jasperstarter pr report.jasper -t generic -f pdf -o report -u sa \
    --db-driver org.hsqldb.jdbcDriver \
    --db-url jdbc:hsqldb:hsql://localhost

For more information take a look in the docs directory of the distibution
archive or read the [Usage][] page online.

### Python Integration using public API

JasperStarter exposes an API which can be used with [jpy][] to
provide direct access from Python:

    #
    # Load the JVM. See the jpy docs for details.
    #
    import jpyutil
    jpyutil.init_jvm(jvm_maxmem='512M', jvm_classpath=['.../jasperstarter.jar'])
    #
    # Load the Java types needed.
    #
    import jpy
    Arrays = jpy.get_type('java.util.Arrays')
    File = jpy.get_type('java.io.File')
    Report = jpy.get_type('de.cenote.jasperstarter.Report')
    Config = jpy.get_type('de.cenote.jasperstarter.Config')
    DsType = jpy.get_type('de.cenote.jasperstarter.types.DsType')
    #
    # Create the JasperStarter configuration. See Config.java for details.
    #
    config = Config()
    config.setInput('jsonql.jrxml')
    config.setOutput('contacts.pdf')
    config.setDbType(DsType.json)
    config.setDataFile(File('contacts.json'))
    config.setJsonQuery('contacts.person')
    config.setOutputFormats(Arrays.asList([]))
    #
    # Run the report. See Report.java for details.
    #
    instance = Report(config, File(config.getInput()))
    instance.fill()
    instance.exportPdf()

See the examples/python directory for a fuller example.

### Release Notes

See [Changes] for a history of changes.


#### Known Bugs

For upcoming issues see [Issues][]


### Feedback

Feedback is always welcome! If you have a question, found a bug or are
missing a feature, open an issue in the [Issuetracker][].

Pull requests are accepted only from authorized collaborators. See
[CONTRIBUTING.md](https://github.com/smart145/jasperstarter/blob/main/CONTRIBUTING.md).


### Development

The sourcecode of this fork is available at [github.com/smart145/jasperstarter][].
The original sourcecode by Cenote GmbH is at [bitbucket.org/cenote/jasperstarter][].

JasperStarter needs a JDK 17 or later to build.

JasperStarter is build with [Maven][]. 

To get a distribution package run:

    $ mvn package -P release

or if you build from the current default branch you better use:

    $ mvn package -P release,snapshot

**Attention! You cannot execute** `target/jasperstarter.jar`
**without having it\'s dependencies in** `../lib` ! See **dev** profile below!

If you want to build the Windows setup.exe, you need to have _nsis_ in your
search path (works on Linux too, for example `sudo apt-get install nsis`)
and add the **windows-setup** profile to your build:

    $ mvn package -P release,windows-setup

or

    $ mvn package -P release,windows-setup,snapshot

While developing you may want to have a quicker build. The **dev** profile
excludes some long running reports and the compressed archives. Instead it puts
the build result into _target/jasperstarter-dev-bin_.

    $ mvn package -P dev

Now you can execute JasperStarter without IDE:

    $ target/jasperstarter-dev-bin/bin/jasperstarter

or

    $ java -jar target/jasperstarter-dev-bin/lib/jasperstarter.jar

During development you might want not to be annoyed by tests. So the following
options are useful:

    $ mvn package -P dev -D skipTests

or

    $ mvn package -P dev -D maven.test.failure.ignore=true

To run JasperStarter from within your IDE add _\--jdbc-dir jdbc_ to the argument
list of your run configuration. Otherwise you will get an error:

    Error, (...)/JasperStarter/target/classes/jdbc is not a directory!

Put your jdbc drivers in the _./jdbc_ directory of the project to invoke
JasperStarter from within your IDE to call up a database based report.


### License

Copyright 2012-2022 Cenote GmbH.
Modifications Copyright 2026 Smart 145.

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

   http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.

[github.com/smart145/jasperstarter]:https://github.com/smart145/jasperstarter
[JasperReports]:http://community.jaspersoft.com/project/jasperreports-library
[Maven]:http://maven.apache.org/
[Releases]:https://github.com/smart145/jasperstarter/releases
[bitbucket.org/cenote/jasperstarter]:http://bitbucket.org/cenote/jasperstarter
[Issuetracker]:https://github.com/smart145/jasperstarter/issues
[Usage]:https://github.com/smart145/jasperstarter/blob/main/src/site/apt/usage.apt
[Issues]:https://github.com/smart145/jasperstarter/issues
[Changes]:https://github.com/smart145/jasperstarter/blob/main/CHANGES
[jpy]:https://github.com/bcdev/jpy
