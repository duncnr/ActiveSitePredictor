{-# LANGUAGE ForeignFunctionInterface #-}

module ASPLib where

import Data.Retrieval
import Data.Parser
import Data.Aggregate
import Data.Space3D
import Data.Score

import Foreign (Ptr, poke, free)
import Foreign.C.Types (CSize, CInt(..))
import Foreign.C.String (CString, peekCString)
import Foreign.Marshal.Array
      -- implement vectors from Ca based on side-chain atoms
-- import Data.Score -- find neighbors

-- cpp calls
-- foreign export ccall getMap :: CString -> CInt -> Ptr CSize -> IO (Ptr Point)
-- foreign export ccall freePoints :: Ptr a -> IO ()

getMap :: CString -> CInt -> Ptr CSize -> IO (Ptr Point)
getMap cid ct lp = 
   do
      id <- peekCString cid
      d <- retrieval_pipe id
      let 
         ps = aggregate_pipe $ parser_pipe d
      ss <- score_pipe_debug 10 ps
      let 
         pts = get_aa_points ss
      psp <- newArray pts
      poke lp (fromIntegral $ length pts)
      return psp
{-  
      let 
         t = fromIntegral ct
         ps = get_aa_points . score_pipe t . aggregate_pipe $ parser_pipe d
      psp <- newArray ps
      poke lp (fromIntegral $ length ps)
      return psp
      -}

freePoints :: Ptr a -> IO ()
freePoints = free

get_aa_points :: [AminoAcidSite] -> [Point]
get_aa_points = map coords

get_aa_snds :: [(Double, AminoAcidSite)] -> [Point]
get_aa_snds = map (\(s,a) -> coords a)
 
-- debug_pipe :: String -> Int -> IO ([(Double, AminoAcidSite)])
debug_pipe id t =
   do
      d <- retrieval_pipe id
      return . score_pipe t . aggregate_pipe $ parser_pipe d

main :: IO ()
main =
   do
      putStrLn "Enter RCSB protein ID: "
      id <- getLine
      d <- retrieval_pipe id
      putStrLn "\nRETRIEVED"
      let 
         p = parser_pipe d
      putStrLn "\nPARSED"
      let
         a = aggregate_pipe p
      putStrLn "\nAGGREGATED"
      let
         s = score_pipe 5 a
      putStrLn "\nSCORED"
      mapM_ print s

