import type { AppProps } from 'next/app'
import Navbar from '../components/Navbar' // Adjust the path to your Navbar component if needed

export default function App({ Component, pageProps }: AppProps) {
  return (
    <>
      <Navbar />
      <Component {...pageProps} />
    </>
  )
}
