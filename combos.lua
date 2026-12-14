local Combos = {
    Mode = {
        Inactive          = 0,
        LeftTrigger       = 1,
        RightTrigger      = 2,
        BothTriggersLeft  = 3,
        BothTriggersRight = 4,
    },
};

-- Minimum and maximum allowed tap layers (1 = single hold only / multi-tap disabled).
Combos.MinTapLayers = 1;
Combos.MaxAllowedTapLayers = 99;

function Combos.ClampTapLayers(value)
    local layers = math.floor(tonumber(value) or 2);
    if (layers < Combos.MinTapLayers) then
        return Combos.MinTapLayers;
    end
    if (layers > Combos.MaxAllowedTapLayers) then
        return Combos.MaxAllowedTapLayers;
    end
    return layers;
end

function Combos.GetMaxTapLayers()
    if (type(gSettings) == 'table') then
        if (gSettings.MaxTapLayers ~= nil) then
            return Combos.ClampTapLayers(gSettings.MaxTapLayers);
        end
        if (gSettings.EnableDoubleTap == false) then
            return 1;
        end
    end
    return 2;
end

-- Returns total number of combo states for a given tap layer count.
-- States 1..4 are always LT, RT, LTRT, RTLT; tap count k >= 2 maps to:
--   Left  k taps -> 2*k + 1 (e.g., 5 = LT2, 7 = LT3, 9 = LT4, ...)
--   Right k taps -> 2*k + 2 (e.g., 6 = RT2, 8 = RT3, 10 = RT4, ...)
function Combos.GetStateCount(maxTapLayers)
    local layers = Combos.ClampTapLayers(maxTapLayers or Combos.GetMaxTapLayers());
    if (layers <= 1) then
        return 4;
    end
    return (layers * 2) + 2;
end

function Combos.GetTapState(side, tapCount)
    local count = math.max(1, math.floor(tonumber(tapCount) or 1));
    local isLeft = (side == 'Left');
    if (count == 1) then
        return isLeft and Combos.Mode.LeftTrigger or Combos.Mode.RightTrigger;
    end
    return (count * 2) + (isLeft and 1 or 2);
end

function Combos.IsMultiTapState(comboState)
    return (type(comboState) == 'number') and (comboState >= 5);
end

function Combos.GetTapCount(comboState)
    if (type(comboState) ~= 'number') or (comboState < 1) then
        return 0;
    end
    if (comboState == Combos.Mode.LeftTrigger) or (comboState == Combos.Mode.RightTrigger) then
        return 1;
    end
    if (comboState >= 5) then
        return math.floor((comboState - 1) / 2);
    end
    return 1;
end

function Combos.GetComboPrefix(comboState)
    if (comboState == Combos.Mode.LeftTrigger) then
        return 'LT';
    elseif (comboState == Combos.Mode.RightTrigger) then
        return 'RT';
    elseif (comboState == Combos.Mode.BothTriggersLeft) then
        return 'LTRT';
    elseif (comboState == Combos.Mode.BothTriggersRight) then
        return 'RTLT';
    elseif (type(comboState) == 'number') and (comboState >= 5) then
        local tapCount = math.floor((comboState - 1) / 2);
        local sidePrefix = (comboState % 2 == 1) and 'LT' or 'RT';
        return string.format('%s%d', sidePrefix, tapCount);
    end
    return nil;
end

function Combos.GetButtonAlias(comboState, buttonIndex)
    local prefix = Combos.GetComboPrefix(comboState);
    if (prefix == nil) then
        return nil;
    end
    return string.format('%s:%d', prefix, buttonIndex);
end

function Combos.GetStateName(comboState)
    if (comboState == Combos.Mode.LeftTrigger) then
        return 'Left Trigger';
    elseif (comboState == Combos.Mode.RightTrigger) then
        return 'Right Trigger';
    elseif (comboState == Combos.Mode.BothTriggersLeft) then
        if (type(gSettings) == 'table') and (gSettings.EnablePriority == false) then
            return 'Both Triggers';
        end
        return 'Both Triggers (Left First)';
    elseif (comboState == Combos.Mode.BothTriggersRight) then
        return 'Both Triggers (Right First)';
    elseif (type(comboState) == 'number') and (comboState >= 5) then
        local tapCount = math.floor((comboState - 1) / 2);
        local sideLabel = (comboState % 2 == 1) and 'Left Trigger' or 'Right Trigger';
        if (tapCount == 2) then
            return string.format('%s (Double Tap)', sideLabel);
        elseif (tapCount == 3) then
            return string.format('%s (Triple Tap)', sideLabel);
        else
            return string.format('%s (%dx Tap)', sideLabel, tapCount);
        end
    end
    return 'Inactive';
end

return Combos;
