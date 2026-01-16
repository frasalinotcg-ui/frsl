/// <reference types="vite/client" />

// Figma asset module declarations
declare module 'figma:asset/*' {
  const src: string;
  export default src;
}

// Motion module declaration
declare module 'motion/react' {
  export * from 'framer-motion';
}