{-# LANGUAGE InstanceSigs #-}

module Data.Space3D where

import Foreign
import Foreign.C.Types

data Point = Point !Double !Double !Double
   deriving (Show)

instance Storable Point 
   where
      sizeOf :: Point -> Int
      sizeOf _ = 3 * sizeOf (undefined :: CDouble)

      alignment :: Point -> Int
      alignment _ = alignment (undefined :: CDouble)

      peek :: Ptr Point -> IO Point
      peek ptr = do
         x <- peekElemOff (castPtr ptr :: Ptr CDouble) 0
         y <- peekElemOff (castPtr ptr :: Ptr CDouble) 1
         z <- peekElemOff (castPtr ptr :: Ptr CDouble) 2
         return $ Point (realToFrac x) (realToFrac y) (realToFrac z)

      poke :: Ptr Point -> Point -> IO ()
      poke ptr (Point x y z) = do
         let p = castPtr ptr :: Ptr CDouble
         pokeElemOff p 0 (realToFrac x)
         pokeElemOff p 1 (realToFrac y)
         pokeElemOff p 2 (realToFrac z)

set_point :: Double -> Double -> Double -> Point
set_point x y z = Point x y z
