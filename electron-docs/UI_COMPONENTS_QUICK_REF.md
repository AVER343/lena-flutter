# UI Components Quick Reference

## Import
```tsx
import { Button, Input, Textarea, Select, Checkbox } from '@UI';
```

## Button

### Variants
```tsx
<Button variant="primary">Primary</Button>
<Button variant="secondary">Secondary</Button>
<Button variant="icon"><FiSettings /></Button>
<Button variant="icon-small"><FiX /></Button>
<Button variant="danger">Delete</Button>
<Button variant="ghost">Ghost</Button>
```

### States
```tsx
<Button isLoading>Loading...</Button>
<Button disabled>Disabled</Button>
<Button isActive>Active</Button>
<Button className="recording"><FiMic /></Button>
```

### Sizes (non-icon)
```tsx
<Button size="sm">Small</Button>
<Button size="md">Medium (default)</Button>
<Button size="lg">Large</Button>
```

## Input

### Basic
```tsx
<Input
    type="text"
    placeholder="Enter text..."
    value={value}
    onChange={(e) => setValue(e.target.value)}
/>
```

### With Label
```tsx
<Input
    label="Email"
    type="email"
    placeholder="you@example.com"
/>
```

### With Icon
```tsx
<Input
    icon={<FiSearch />}
    placeholder="Search..."
/>
```

### With Error
```tsx
<Input
    label="Username"
    error="Username is required"
/>
```

### With Helper Text
```tsx
<Input
    label="Password"
    type="password"
    helperText="Must be at least 8 characters"
/>
```

## Textarea

### Basic
```tsx
<Textarea
    rows={4}
    placeholder="Enter description..."
    value={value}
    onChange={(e) => setValue(e.target.value)}
/>
```

### With Label
```tsx
<Textarea
    label="Description"
    rows={3}
/>
```

### With Error
```tsx
<Textarea
    label="Notes"
    error="This field is required"
/>
```

## Select

### With Options Array
```tsx
<Select
    label="Priority"
    options={[
        { value: 'low', label: 'Low' },
        { value: 'medium', label: 'Medium' },
        { value: 'high', label: 'High' },
    ]}
    value={priority}
    onChange={(e) => setPriority(e.target.value)}
/>
```

### With Children
```tsx
<Select label="Country">
    <option value="us">United States</option>
    <option value="ca">Canada</option>
</Select>
```

## Checkbox

### Basic
```tsx
<Checkbox
    label="I agree to the terms"
    checked={agreed}
    onChange={(e) => setAgreed(e.target.checked)}
/>
```

### With Helper Text
```tsx
<Checkbox
    label="Enable notifications"
    helperText="You'll receive email updates"
/>
```

## Common Patterns

### Form Row
```tsx
<div style={{ display: 'flex', gap: '16px' }}>
    <Input label="First Name" style={{ flex: 1 }} />
    <Input label="Last Name" style={{ flex: 1 }} />
</div>
```

### Modal Footer
```tsx
<div className="modal-footer">
    <Button variant="secondary" onClick={onClose}>
        Cancel
    </Button>
    <Button variant="primary" type="submit">
        Save
    </Button>
</div>
```

### Search with Icon
```tsx
<Input
    icon={<FiSearch />}
    placeholder="Search..."
    value={searchQuery}
    onChange={(e) => setSearchQuery(e.target.value)}
/>
```

### Icon Button with Tooltip
```tsx
<Button
    variant="icon"
    title="Settings"
    onClick={handleSettings}
>
    <FiSettings />
</Button>
```

## Migration Checklist

- [ ] Replace `<button className="btn btn-primary">` with `<Button variant="primary">`
- [ ] Replace `<button className="btn btn-secondary">` with `<Button variant="secondary">`
- [ ] Replace `<button className="btn-icon">` with `<Button variant="icon">`
- [ ] Replace `<input className="input-field">` with `<Input />`
- [ ] Replace `<textarea className="input-field">` with `<Textarea />`
- [ ] Replace `<select className="input-field">` with `<Select />`
- [ ] Replace manual label/input pairs with component `label` prop
- [ ] Remove inline style objects for spacing (components handle this)
- [ ] Add `@UI` import at the top of the file

## Theming

All components automatically use these CSS variables:
- `--accent` - Primary accent color
- `--text-primary`, `--text-secondary`, `--text-tertiary` - Text colors
- `--input-bg`, `--input-border` - Input styling
- `--btn-primary-bg`, `--btn-primary-text` - Button colors
- `--radius-sm`, `--radius-md` - Border radius
- `--font-scale`, `--icon-scale` - Scaling

No manual theme handling needed!
