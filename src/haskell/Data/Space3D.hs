{-# LANGUAGE InstanceSigs #-}

module Data.Space3D where

import Foreign
import Foreign.C.Types
import Data.Int (Int32)

data Point = 
   Point {
      xc :: !Double,
      yc :: !Double,
      zc :: !Double,
      af :: !Bool }
   deriving (Show)

instance Storable Point 
   where
      sizeOf :: Point -> Int
      sizeOf _ = 32

      alignment :: Point -> Int
      alignment _ = 8

      peek :: Ptr Point -> IO Point
      peek ptr = 
         do
            x <- peekByteOff ptr 0
            y <- peekByteOff ptr 8
            z <- peekByteOff ptr 16
            f <- peekByteOff ptr 24 :: IO Int32
            return $ 
               Point { 
                  xc = x,
                  yc = y,
                  zc = z,
                  af = (f /= 0)
               }

      poke :: Ptr Point -> Point -> IO ()
      poke ptr p = 
         do
            pokeByteOff ptr 0 $ xc p
            pokeByteOff ptr 8 $ yc p
            pokeByteOff ptr 16 $ zc p
            pokeByteOff ptr 24 $ 
               if af p then 1 else 0 :: Int32

magnitude :: Point -> Double
magnitude p = sqrt (x * x + y * y + z * z)
   where
      x = xc p
      y = yc p
      z = zc p

euclidean_dist :: Point -> Point -> Double
euclidean_dist a b = magnitude $ sub_points b a

normalize :: Point -> Point
normalize p
   | m == 0 = scale_point p 0
   | otherwise = scale_point p (1.0 / m)
   where 
      m = magnitude p

mean_pos :: [Point] -> Point
mean_pos ps = scale_point total (1.0 / n)
   where 
      total = foldl add_points 
         (Point { xc = 0, yc = 0, zc = 0, af = False }) ps
      n = fromIntegral (length ps)

dot_product :: Point -> Point -> Double
dot_product p1 p2 = x1 * x2 + y1 * y2 + z1 * z2
   where
      x1 = xc p1
      y1 = yc p1
      z1 = zc p1

      x2 = xc p2
      y2 = yc p2
      z2 = zc p2

scale_point :: Point -> Double -> Point
scale_point p s = 
   Point { 
      xc = s * x,
      yc = s * y,
      zc = s * z,
      af = af p
   }
   where 
      x = xc p
      y = yc p
      z = zc p

add_points :: Point -> Point -> Point
add_points p1 p2 = 
   Point { 
      xc = x1 + x2,
      yc = y1 + y2,
      zc = z1 + z2,
      af = False
   } 
   where
      x1 = xc p1
      y1 = yc p1
      z1 = zc p1

      x2 = xc p2
      y2 = yc p2
      z2 = zc p2

sub_points :: Point -> Point -> Point
sub_points p1 p2 =
   Point { 
      xc = x1 - x2, 
      yc = y1 - y2, 
      zc = z1 - z2, 
      af = False
   }
   where
      x1 = xc p1
      y1 = yc p1
      z1 = zc p1

      x2 = xc p2
      y2 = yc p2
      z2 = zc p2

init_point :: Double -> Double -> Double -> Point
init_point x y z = 
   Point { 
      xc = x, 
      yc = y, 
      zc = z, 
      af = False 
   }

