import React from 'react'
import { Icons } from './Icons'
import { THEMES, THEME_DOTS, ssj } from './constants'

export default function SettingsPanel({ cfg, setCfg, voices, onClose, onSpeak, t }) {
  const update = (k, v) => {
    const next = { ...cfg, [k]: v }
    setCfg(next)
    ssj('alisa_cfg2', next)
  }

  return (
    <div className="sett-overlay">
      <div className="sett-backdrop" onClick={onClose} />
      <div className="sett-panel">
        <div className="sett-head">
          <h2>{t.sTitle}</h2>
          <button className="cls-btn" onClick={onClose}>{Icons.x}</button>
        </div>
        <div className="sett-body">
          <div className="stt">{t.s1}</div>
          <div className="slblock">
            <div className="sltop">
              <span style={{ fontSize: '13px', fontWeight: '500' }}>{t.sPitch}</span>
              <span className="slval">{cfg.pitch?.toFixed(1)}</span>
            </div>
            <input type="range" min="0.5" max="2" step="0.1" value={cfg.pitch || 1.1}
              onChange={e => update('pitch', +e.target.value)} />
            <div className="slhint"><span>{t.slow}</span><span>{t.normal}</span><span>{t.fast}</span></div>
          </div>
          <div className="slblock">
            <div className="sltop">
              <span style={{ fontSize: '13px', fontWeight: '500' }}>{t.sRate}</span>
              <span className="slval">{cfg.rate?.toFixed(2)}</span>
            </div>
            <input type="range" min="0.5" max="2" step="0.05" value={cfg.rate || 0.95}
              onChange={e => update('rate', +e.target.value)} />
            <div className="slhint"><span>{t.slow}</span><span>{t.normal}</span><span>{t.fast}</span></div>
          </div>
          <div className="slblock">
            <div className="sltop">
              <span style={{ fontSize: '13px', fontWeight: '500' }}>{t.sVol}</span>
              <span className="slval">{Math.round((cfg.vol || 1) * 100)}%</span>
            </div>
            <input type="range" min="0" max="1" step="0.05" value={cfg.vol || 1}
              onChange={e => update('vol', +e.target.value)} />
            <div className="slhint"><span>{t.low}</span><span>50%</span><span>{t.high}</span></div>
          </div>
          <div className="srow">
            <div className="slft">
              <div className="sico ic-v">{Icons.vol}</div>
              <div><div className="slbl">{t.sVoice}</div></div>
            </div>
            <select className="ssel" value={cfg.vi ?? -1} onChange={e => update('vi', +e.target.value)}>
              <option value="-1">— {t.sAuto} —</option>
              {voices.map((v, i) => <option key={i} value={i}>{v.name}</option>)}
            </select>
          </div>
          <div className="srow">
            <div className="slft">
              <div className="sico ic-a">{Icons.play}</div>
              <div className="slbl">{t.sTest}</div>
            </div>
            <button className="tbtn" onClick={() => onSpeak(t.aWelcome)}>{Icons.play} Test</button>
          </div>
          <div className="srow">
            <div className="slft">
              <div className="sico ic-r">{Icons.voloff}</div>
              <div className="slbl">{t.sMute}</div>
            </div>
            <label className="tog">
              <input type="checkbox" checked={cfg.muted || false} onChange={e => update('muted', e.target.checked)} />
              <span className="tsl" />
            </label>
          </div>
          <div className="sdiv" />
          <div className="stt">{t.s2}</div>
          <div className="srow">
            <div className="slft">
              <div className="sico ic-n">🌐</div>
              <div className="slbl">{t.sLang}</div>
            </div>
            <div style={{ display: 'flex', background: 'var(--bg4)', borderRadius: '8px', padding: '2px', gap: '2px' }}>
              <button style={{ padding: '4px 10px', borderRadius: '6px', fontSize: '12px', fontWeight: '600', cursor: 'pointer', border: 'none', background: 'var(--accent)', color: '#fff' }}>UZ</button>
            </div>
          </div>
          <div className="srow">
            <div className="slft">
              <div className="sico ic-n">{cfg.theme === 'light' ? Icons.sun : Icons.moon}</div>
              <div className="slbl">{t.sTheme}</div>
            </div>
          </div>
          <div className="theme-chips">
            {THEMES.map((th, i) => (
              <button key={th} className={`theme-chip ${cfg.theme === th ? 'active' : ''}`}
                onClick={() => {
                  update('theme', th)
                  document.body.setAttribute('data-theme', th === 'dark' ? '' : th)
                }}>
                <div className="theme-dot" style={{ background: THEME_DOTS[i] }} />
                {t.themes[i]}
              </button>
            ))}
          </div>
          <div className="sdiv" />
          <div className="stt">{t.s4}</div>
          <button className="dbtn dbtn-red" onClick={() => {
            if (window.confirm(t.sClearQ)) {
              ssj('bil_v7', [])
              window.location.reload()
            }
          }}>
            {Icons.trash} {t.sClear}
          </button>
          <button className="dbtn dbtn-amber" onClick={() => {
            const d = { pitch: 1.1, rate: 0.95, vol: 1, muted: false, vi: -1, theme: 'dark' }
            setCfg(d)
            ssj('alisa_cfg2', d)
            document.body.setAttribute('data-theme', '')
          }}>
            {Icons.cog} {t.sReset}
          </button>
        </div>
      </div>
    </div>
  )
}
