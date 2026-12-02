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

magnitude :: Point -> Double
magnitude (Point x y z) = sqrt (x * x + y * y + z * z)

euclidean_dist :: Point -> Point -> Double
euclidean_dist a b = magnitude $ sub_points b a

negate_point :: Point -> Point 
negate_point (Point x y z) = Point (negate x) (negate y) (negate z)

normalize :: Point -> Point
normalize p
   | m == 0 = Point 0 0 0
   | otherwise = scale_point p (1 / m)
   where 
      m = magnitude p

mean_pos :: [Point] -> Point
mean_pos ps = scale_point total (1.0 / n)
   where 
      total = foldl add_points (Point 0 0 0) ps
      n = fromIntegral (length ps)

scale_point :: Point -> Double -> Point
scale_point (Point x y z) s = Point (s * x) (s * y) (s * z)

dot_product :: Point -> Point -> Double
dot_product (Point x1 y1 z1) (Point x2 y2 z2) = x1 * x2 + y1 * y2 + z1 * z2

add_points :: Point -> Point -> Point
add_points (Point x1 y1 z1) (Point x2 y2 z2) =
   Point (x1 + x2) (y1 + y2) (z1 + z2)

sub_points :: Point -> Point -> Point
sub_points (Point x1 y1 z1) (Point x2 y2 z2) =
   Point (x1 - x2) (y1 - y2) (z1 - z2)

