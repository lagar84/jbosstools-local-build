@echo off
rem Build agregador local dos forks JBoss Tools.
rem Uso:  build.cmd                -> clean verify sem testes
rem       build.cmd -o             -> idem, offline (depois do primeiro build)
rem       build.cmd <args maven>   -> argumentos extras repassados ao Maven
rem Resultado: site\target\repository (update site) e site\target\*.zip

setlocal
if "%JAVA_HOME%"=="" set "JAVA_HOME=%USERPROFILE%\progs\java21"
set "MVN=%USERPROFILE%\.m2\wrapper\dists\apache-maven-3.9.16\56ba1f9f\bin\mvn.cmd"
if not exist "%MVN%" set "MVN=mvn"

cd /d "%~dp0"
call "%MVN%" -B clean verify -DskipTests %*
endlocal
