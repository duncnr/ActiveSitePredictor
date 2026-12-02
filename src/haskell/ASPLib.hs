{-# LANGUAGE ForeignFunctionInterface #-}

module ASPLib where

import Data.Retrieval
import Data.Parser
import Data.Aggregate
import Data.Space3D
import Data.Score

import Foreign (Ptr, poke, free)
import Foreign.C.Types (CSize, CInt)
import Foreign.C.String (CString, peekCString)
import Foreign.Marshal.Array
      -- implement vectors from Ca based on side-chain atoms
-- import Data.Score -- find neighbors

-- cpp calls
foreign export ccall getMap :: CString -> Ptr CSize -> IO (Ptr Point)
foreign export ccall freePoints :: Ptr a -> IO ()

getMap :: CString -> Ptr CSize -> IO (Ptr Point)
getMap cid lp = 
   do
      id <- peekCString cid
      d <- retrieval_pipe id
      let 
         ps = get_aa_points . aggregate_pipe $ parser_pipe d
      psp <- newArray ps
      poke lp (fromIntegral $ length ps)
      return psp

getActiveSite :: CString -> CInt -> Ptr CSize -> IO (Ptr Point)
getActiveSite cid ct lp =
   do 
      id <- peekCString cid
      d <- retrieval_pipe id
      let 
         ps = get_aa_points . score_pipe t . aggregate_pipe $ parser_pipe d
         t = fromIntegral ct
      psp <- newArray ps
      poke lp (fromIntegral $ length ps)
      return psp

freePoints :: Ptr a -> IO ()
freePoints = free

get_aa_points :: [AminoAcidSite] -> [Point]
get_aa_points = map coords
 
debug_pipe :: String -> IO [Point]
debug_pipe id =
   do
      d <- retrieval_pipe id
      return (get_aa_points $ aggregate_pipe $ parser_pipe d)

main :: IO ()
main =
   do
      putStrLn "Enter RCSB protein ID: "
      id <- getLine
      putStrLn "First 10: "
      as <- debug_pipe id
      mapM_ print $ (take 10 $ as)

