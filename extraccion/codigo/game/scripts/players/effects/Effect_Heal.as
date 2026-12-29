package players.effects
{
   import battle.Battle;
   
   public class Effect_Heal extends Effect
   {
      
      public function Effect_Heal(param1:Object, param2:int)
      {
         super(param1,param2);
      }
      
      override protected function InitializeEffect() : void
      {
         super.InitializeEffect();
         _target = TARGET_ME;
         _inmediateConsumption = true;
         _affectsAt = Battle.STATE_UPDATE_EFFECTS_3;
         _isconsumedAt = Battle.STATE_UPDATE_EFFECTS_3;
         _isAnnounceable = true;
      }
      
      override public function DoesEffect() : Boolean
      {
         if(_source == SOURCE_ITEM)
         {
            _chance = 100;
         }
         else
         {
            _chance = int(_effectData.chance);
         }
         return Math.random() <= _chance / 100;
      }
      
      override public function CalculateEffect() : void
      {
         if(_source == SOURCE_ITEM)
         {
            _effectCalculatedPower = _power / 2 + _alienTarget.hp * (_power / 100);
            _hits = _baseHits + 1;
         }
         else
         {
            _effectCalculatedPower = _alienTarget.hp * (_power / 100);
            _hits = _baseHits + int(_effectData.minturns) + Math.ceil(Math.random() * (int(_effectData.maxturns) - int(_effectData.minturns)));
         }
         if(_effectCalculatedPower <= 0)
         {
            _effectCalculatedPower = 1;
         }
      }
      
      override protected function Affect() : void
      {
         super.Affect();
         _alienTarget.currentHp += _effectCalculatedPower;
      }
   }
}

