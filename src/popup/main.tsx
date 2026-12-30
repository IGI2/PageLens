import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { App } from './App'
import './index.css'

// For the `safari:` styles in index.css.
if (__SAFARI_BUILD__) document.documentElement.dataset.browser = 'safari'

const root = document.getElementById('root')
if (!root) throw new Error('PageLens: #root element not found')

createRoot(root).render(
  <StrictMode>
    <App />
  </StrictMode>,
)
