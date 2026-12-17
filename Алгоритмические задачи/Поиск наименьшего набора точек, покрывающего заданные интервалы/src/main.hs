import Data.List (sortBy)
import Data.Function (on)

type Interval = (Double, Double)

minPoints :: [Interval] -> [Double]
minPoints [] = []
minPoints intervals =
    let sorted = sortBy (compare `on` snd) intervals
        (_, b) = head sorted
        rest = filter (\(x, y) -> not (x <= b && b <= y)) (tail sorted)
    in b : minPoints rest

checkCoverage :: [Interval] -> [Double] -> Bool
checkCoverage intervals points =
    all (\(a, b) -> any (\p -> a <= p && p <= b) points) intervals

main :: IO ()
main = do
    let intervals = [(1, 3), (2, 4), (3, 5), (6, 8)] :: [Interval]
    let points = minPoints intervals
    putStrLn $ "Исходные интервалы: " ++ show intervals
    putStrLn $ "Выбранные точки:    " ++ show points
    putStrLn $ "Проверка покрытия:  " ++ show (checkCoverage intervals points)