# jbosstools-local-build

Build agregador que mantém um subconjunto do JBoss Tools (projeto arquivado) funcionando em
versões novas do Eclipse. Gera **um único update site autossuficiente** para o Eclipse 2026-06 (4.40).

## Features no update site

| Feature | Repositório |
|---|---|
| `org.jboss.tools.cdi.faces.feature` | jbosstools-javaee |
| `org.jboss.tools.common.feature` | jbosstools-base |
| `org.jboss.tools.jst.feature` | jbosstools-jst |
| `org.jboss.tools.jsf.feature` (**sem o editor visual VPE**: o editor HTML abre só com a aba Source) | jbosstools-javaee |
| `org.hibernate.eclipse.feature` + `org.jboss.tools.hibernate.orm.runtime.feature` | jbosstools-hibernate |
| `org.jboss.tools.maven.feature` | jbosstools-central |
| `org.jboss.tools.maven.sourcelookup.feature` (**sem a parte de servidor JBoss/WildFly**; o "Attach Sources" para bibliotecas continua) | jbosstools-central |

Ficam numa categoria separada, "dependências": as features e bundles de suporte da base e as bibliotecas que o
Eclipse 2026-06 não traz mais (commons-lang 2.6, commons-exec 1.3, Jackson, reload4j, velocity 1.7).

## Pré-requisitos

- JDK 21 e Maven 3.9.9+ (o `build.cmd` usa `%USERPROFILE%\progs\java21` e o Maven do cache do wrapper, se existirem).
- Os forks clonados **lado a lado** com esta pasta, na branch `eclipse-2026-06`:

```
C:\GHjboss\
  jbosstools-build\        (parent pom)
  jbosstools-base\
  jbosstools-jst\
  jbosstools-javaee\
  jbosstools-hibernate\
  jbosstools-central\
  jbosstools-local-build\  (este repositório)
```

## Como compilar

1. Uma vez, e sempre que o parent mudar:

   ```
   cd ..\jbosstools-build\parent
   mvn install
   ```

2. Build do agregador:

   ```
   build.cmd
   ```

   Equivale a `mvn -B clean verify -DskipTests`. Argumentos extras são repassados ao Maven (ex.: `build.cmd -o`).

Resultado: `site\target\repository` (update site) e `site\target\jbosstools-local-build.site-*.zip`.

## Como instalar

No Eclipse: *Help > Install New Software... > Add... > Local...* e escolha `site\target\repository`
(ou *Archive...* com o zip). Além deste site, só é preciso o site oficial do release
(`https://download.eclipse.org/releases/2026-06/`), que já vem configurado no Eclipse.
Nenhum site do JBoss Tools é necessário.

Instalação sem interface gráfica (p2 director):

```
eclipsec.exe -nosplash -application org.eclipse.equinox.p2.director ^
  -repository file:/C:/GHjboss/jbosstools-local-build/site/target/repository,https://download.eclipse.org/releases/2026-06/ ^
  -installIU org.jboss.tools.jsf.feature.feature.group,org.jboss.tools.cdi.faces.feature.feature.group,...
```

## Como funciona

| Arquivo | Função |
|---|---|
| `pom.xml` | Reactor Tycho com só os plugins e features necessários, apontando para `../jbosstools-*/...` (sem testes). Uma mudança na base é vista por jst/javaee no mesmo build. Parent: `../jbosstools-build/parent`. |
| `targetplatform/jbosstools-local-2026-06.target` | Target platform: features do pacote Eclipse JEE 2026-06 (WTP, JSF Tools, Dali, DTP, m2e, m2e-wtp, GEF, EMF, PDE) + bibliotecas antigas do Maven Central. |
| `.mvn/maven.config` | Ativa o perfil `local-target` do parent (com `-Dno-target-platform`), aponta todas as propriedades `jbosstools-*-site` para o release do Eclipse (nenhum site JBoss entra na resolução) e desliga a checagem de baseline contra os sites JBoss. |
| `site/category.xml` | Conteúdo do update site. |
| `build.cmd` | Atalho para o build. |

O qualifier das versões vem da hora do build (perfil `local-target` do parent), para todos os módulos:
todos são recompilados contra a nova target platform e precisam de versão maior que a do JBoss Tools
original que possa estar instalado. Pelo mesmo motivo, o perfil desliga o "baseline replace", que
trocava os jars recém-compilados pelos binários publicados em download.jboss.org.

## Para portar para uma versão mais nova do Eclipse

1. No `.target`, troque a URL `releases/2026-06` e revise a lista de features. Ela foi tirada das features de um
   Eclipse JEE limpo, sem as que não interessam ao build: Mylyn, EGit, Wild Web Developer etc.
2. Troque a URL das propriedades `jbosstools-*-site` no `.mvn/maven.config`.
3. Se preciso, atualize `tychoVersion` no parent.
4. Rode o build e corrija os erros de compilação (mudanças de API do Eclipse/GEF/JDT).
5. Teste a instalação num Eclipse JEE limpo, só com este site e o site do release.

## Licença

[Eclipse Public License 2.0](LICENSE) (EPL-2.0), a mesma família de licença do JBoss Tools. A maior parte do
código do JBoss Tools está sob EPL 1.0, que permite a redistribuição sob versões posteriores da EPL.
