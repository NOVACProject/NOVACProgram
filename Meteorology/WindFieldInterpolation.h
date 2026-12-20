#pragma once

#include <vector>

/** Performs a linear interpolation to retrieve values from the given four-dimensional
    vector at all points in time for the provided spatial indices.
    This differens from the function 'InterpolateWind' in that no values are calculated,
    only pure interpolation is performed.
    @throws invalid_argument if values is not a four-dimensional matrix.
*/
void InterpolateValue(
    const std::vector<float>& values,
    const std::vector<size_t>& sizes,
    const std::vector<double>& spatialIndices,
    std::vector<double>& result);
