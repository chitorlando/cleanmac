# Seguridad

[English below](#security)

## Versiones con soporte

Solo la última versión publicada recibe correcciones de seguridad. RocketMac se
actualiza desde **RocketMac → Buscar actualizaciones…**.

## Reportar una vulnerabilidad

**No abras un issue público.** Repórtala en privado desde la pestaña **Security** del
repositorio, con **Report a vulnerability**:
<https://github.com/chitorlando/rocketmac/security/advisories/new>

Incluye, si puedes:

- la versión de RocketMac y de macOS, y si el Mac es Apple silicon o Intel;
- los pasos para reproducirla;
- qué podría conseguir alguien que la aprovechara.

La conversación sigue en ese aviso privado. Cuando haya un arreglo, se publica en una
versión nueva y el aviso se hace público una vez que se puede actualizar.

## Qué interesa especialmente

- Que RocketMac borre algo que no debería, o lo borre sin pasar por la Papelera.
- Que alguien pueda hacer que RocketMac instale una actualización que no publicó este
  proyecto.
- Que RocketMac envíe datos fuera del Mac. Solo debe conectarse a GitHub para buscar y
  descargar actualizaciones.
- Fallos en la firma o en los flujos de publicación que pongan en riesgo los secretos.

Los fallos de macOS o de Sparkle se reportan a Apple o al
[proyecto Sparkle](https://github.com/sparkle-project/Sparkle/security).

---

# Security

## Supported versions

Only the latest release receives security fixes. RocketMac updates from
**RocketMac → Check for Updates…**.

## Reporting a vulnerability

**Don't open a public issue.** Report it privately from the repository's **Security**
tab, with **Report a vulnerability**:
<https://github.com/chitorlando/rocketmac/security/advisories/new>

If you can, include:

- the RocketMac and macOS versions, and whether the Mac is Apple silicon or Intel;
- the steps to reproduce it;
- what someone exploiting it could achieve.

The conversation continues in that private advisory. Once there is a fix, it ships in a
new release and the advisory is made public when people can update.

## Of special interest

- RocketMac deleting something it shouldn't, or deleting without going through the Trash.
- Someone making RocketMac install an update this project didn't publish.
- RocketMac sending data off the Mac. It should only connect to GitHub to check for and
  download updates.
- Flaws in signing or in the release workflows that put the secrets at risk.

Report flaws in macOS or in Sparkle to Apple or to the
[Sparkle project](https://github.com/sparkle-project/Sparkle/security).
